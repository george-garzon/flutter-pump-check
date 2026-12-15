import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform, debugPrint;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thrown when the user backs out of a sign-in / re-auth prompt.
class SignInCancelledException implements Exception {
  const SignInCancelledException();
  @override
  String toString() => 'Sign in cancelled';
}

class AuthService {
  static const _appleProviderId = 'apple.com';
  static const _googleProviderId = 'google.com';

  /// Sign in with Apple is offered on Apple platforms (required by App Store
  /// guideline 4.8 whenever Google sign-in is offered).
  static bool get isAppleSignInAvailable =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  // ---------------------------------------------------------------------------
  // Sign in
  // ---------------------------------------------------------------------------

  Future<UserCredential> signInWithApple() async {
    final provider = AppleAuthProvider()
      ..addScope('email')
      ..addScope('name');

    final UserCredential userCred;
    try {
      userCred = kIsWeb
          ? await FirebaseAuth.instance.signInWithPopup(provider)
          : await FirebaseAuth.instance.signInWithProvider(provider);
    } on FirebaseAuthException catch (e) {
      if (_isCancel(e)) throw const SignInCancelledException();
      rethrow;
    }

    // Apple only returns the name on the very first authorization.
    final user = userCred.user!;
    final appleName = userCred.additionalUserInfo?.profile?['name'];
    if ((user.displayName ?? '').isEmpty && appleName is Map) {
      final full = [appleName['firstName'], appleName['lastName']]
          .whereType<String>()
          .where((s) => s.isNotEmpty)
          .join(' ');
      if (full.isNotEmpty) await user.updateDisplayName(full);
    }

    await _saveUser(FirebaseAuth.instance.currentUser ?? user);
    return userCred;
  }

  Future<UserCredential> signInWithGoogle() async {
    UserCredential userCred;

    if (kIsWeb) {
      final googleProvider = GoogleAuthProvider();
      userCred = await FirebaseAuth.instance.signInWithPopup(googleProvider);
    } else {
      final credential = await _googleCredential();
      userCred = await FirebaseAuth.instance.signInWithCredential(credential);
    }

    await _saveUser(userCred.user!);

    return userCred;
  }

  Future<AuthCredential> _googleCredential() async {
    final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();
    if (gUser == null) throw const SignInCancelledException();
    final gAuth = await gUser.authentication;
    return GoogleAuthProvider.credential(
      accessToken: gAuth.accessToken,
      idToken: gAuth.idToken,
    );
  }

  Future<void> signOut() async {
    final googleSignIn = GoogleSignIn();
    if (!kIsWeb && await googleSignIn.isSignedIn()) {
      await googleSignIn.signOut();
    }
    await FirebaseAuth.instance.signOut();
  }

  /// Human-readable name of the provider the current user signed in with.
  static String providerLabel(User? user) {
    final ids = user?.providerData.map((p) => p.providerId).toSet() ?? {};
    if (ids.contains(_appleProviderId)) return 'Apple';
    if (ids.contains(_googleProviderId)) return 'Google';
    return 'your account';
  }

  // ---------------------------------------------------------------------------
  // Account deletion (App Store guideline 5.1.1(v))
  // ---------------------------------------------------------------------------

  /// Permanently deletes the signed-in user's account and associated data.
  ///
  /// Steps: re-authenticate (Firebase requires a recent login to delete) →
  /// delete Firestore data → delete Storage files → revoke Apple token →
  /// delete the Firebase Auth user → clear local data.
  ///
  /// Throws [SignInCancelledException] if the user cancels re-authentication.
  Future<void> deleteAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final providerIds = user.providerData.map((p) => p.providerId).toSet();
    String? appleAuthCode;

    // 1. Re-authenticate.
    try {
      if (providerIds.contains(_appleProviderId)) {
        final provider = AppleAuthProvider();
        final cred = kIsWeb
            ? await user.reauthenticateWithPopup(provider)
            : await user.reauthenticateWithProvider(provider);
        appleAuthCode = cred.additionalUserInfo?.authorizationCode;
      } else if (providerIds.contains(_googleProviderId)) {
        if (kIsWeb) {
          await user.reauthenticateWithPopup(GoogleAuthProvider());
        } else {
          await user.reauthenticateWithCredential(await _googleCredential());
        }
      }
    } on FirebaseAuthException catch (e) {
      if (_isCancel(e)) throw const SignInCancelledException();
      rethrow;
    }

    final uid = user.uid;

    // 2. Firestore data. Best-effort per step so one rules failure does not
    //    leave the account half-deleted; the user doc + auth user are required.
    await _deleteUserData(uid);

    // 3. Storage (profile photos).
    await _bestEffort('storage', () async {
      final folder = FirebaseStorage.instance.ref('profile_photos/$uid');
      final list = await folder.listAll();
      await Future.wait(list.items.map((r) => r.delete()));
    });

    // 4. Revoke Sign in with Apple token (Apple requirement for SIWA apps).
    if (appleAuthCode != null) {
      await _bestEffort('apple revoke', () {
        return FirebaseAuth.instance.revokeTokenWithAuthorizationCode(
          appleAuthCode!,
        );
      });
    }

    // 5. Delete the auth user itself.
    await user.delete();

    // 6. Disconnect Google + clear local data.
    if (!kIsWeb) {
      await _bestEffort('google disconnect', () async {
        final g = GoogleSignIn();
        if (await g.isSignedIn()) await g.disconnect();
      });
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> _deleteUserData(String uid) async {
    final db = FirebaseFirestore.instance;
    final userRef = db.collection('users').doc(uid);
    final userSnap = await userRef.get();
    final friendIds = List<String>.from(
      userSnap.data()?['friends'] ?? const [],
    );

    // Workouts + their entries subcollections.
    await _bestEffort('workouts', () async {
      final workouts = await db
          .collection('workouts')
          .where('userId', isEqualTo: uid)
          .get();
      for (final doc in workouts.docs) {
        final entries = await doc.reference.collection('entries').get();
        await _deleteDocs(entries.docs.map((d) => d.reference));
        await doc.reference.delete();
      }
    });

    // Legacy weights.
    await _bestEffort('weights', () async {
      final weights = await db
          .collection('weights')
          .where('userId', isEqualTo: uid)
          .get();
      await _deleteDocs(weights.docs.map((d) => d.reference));
    });

    // Friend requests and group invites, sent or received.
    for (final collection in ['friend_requests', 'group_invites']) {
      for (final field in ['fromUserId', 'toUserId']) {
        await _bestEffort('$collection.$field', () async {
          final snap = await db
              .collection(collection)
              .where(field, isEqualTo: uid)
              .get();
          await _deleteDocs(snap.docs.map((d) => d.reference));
        });
      }
    }

    // Messages the user is part of.
    await _bestEffort('messages', () async {
      final snap = await db
          .collection('messages')
          .where('participants', arrayContains: uid)
          .get();
      await _deleteDocs(snap.docs.map((d) => d.reference));
    });

    // Groups: delete the ones they own, leave the rest.
    await _bestEffort('groups', () async {
      final ownedIds = <String>{};
      for (final field in ['ownerId', 'createdBy']) {
        final owned = await db
            .collection('groups')
            .where(field, isEqualTo: uid)
            .get();
        for (final g in owned.docs) {
          if (!ownedIds.add(g.id)) continue;
          final invites = await g.reference.collection('invitations').get();
          await _deleteDocs(invites.docs.map((d) => d.reference));
          await g.reference.delete();
        }
      }
      final memberOf = await db
          .collection('groups')
          .where('memberIds', arrayContains: uid)
          .get();
      for (final g in memberOf.docs) {
        if (ownedIds.contains(g.id)) continue;
        await g.reference.update({
          'memberIds': FieldValue.arrayRemove([uid]),
        });
      }
    });

    // Remove this user from friends' lists.
    for (final friendId in friendIds) {
      await _bestEffort('unfriend $friendId', () {
        return db.collection('users').doc(friendId).update({
          'friends': FieldValue.arrayRemove([uid]),
        });
      });
    }

    // Required: the profile document.
    await userRef.delete();
  }

  Future<void> _deleteDocs(Iterable<DocumentReference> refs) async {
    final list = refs.toList();
    for (var i = 0; i < list.length; i += 400) {
      final batch = FirebaseFirestore.instance.batch();
      for (final ref in list.skip(i).take(400)) {
        batch.delete(ref);
      }
      await batch.commit();
    }
  }

  Future<void> _bestEffort(String label, Future<void> Function() fn) async {
    try {
      await fn();
    } catch (e) {
      debugPrint('deleteAccount: $label failed: $e');
    }
  }

  bool _isCancel(FirebaseAuthException e) {
    final code = e.code.toLowerCase();
    return code.contains('cancel') ||
        code == 'web-context-cancelled' ||
        code == 'popup-closed-by-user' ||
        (e.message?.toLowerCase().contains('1001') ?? false);
  }

  Future<void> _saveUser(User user) async {
    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    final doc = await userRef.get();

    if (!doc.exists) {
      await userRef.set({
        'uid': user.uid,
        'name': user.displayName ?? '',
        'email': user.email ?? '',
        'photoUrl': user.photoURL ?? '',
        'goalCalories': null, // onboarding must set this
        'defaultWorkoutMinutes': 30,
        'workoutTrackingMode': 'appleHealth',
        'streakMode': 'strict',
        'themeMode': 'dark',
        'hiddenFriends': [],
        'score': 0,
        'joinedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
