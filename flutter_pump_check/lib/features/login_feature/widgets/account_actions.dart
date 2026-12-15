import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_pump_check/services/auth/auth_service.dart';

/// Shows the sign-in chooser. Sign in with Apple is listed first and styled
/// per Apple's HIG; Google is offered alongside it (guideline 4.8).
///
/// Returns true when the user ends up signed in.
Future<bool> showSignInOptions(BuildContext context) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => const _SignInOptionsSheet(),
  );
  return result ?? false;
}

class _SignInOptionsSheet extends StatefulWidget {
  const _SignInOptionsSheet();

  @override
  State<_SignInOptionsSheet> createState() => _SignInOptionsSheetState();
}

class _SignInOptionsSheetState extends State<_SignInOptionsSheet> {
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() signIn) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await signIn();
      if (mounted) Navigator.of(context).pop(true);
    } on SignInCancelledException {
      if (mounted) setState(() => _busy = false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = 'Sign in failed. Please try again.';
        });
      }
      debugPrint('Sign in failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = AuthService();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Save your progress',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to sync workouts, friends and groups across devices.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            if (AuthService.isAppleSignInAvailable) ...[
              _ProviderButton(
                label: 'Sign in with Apple',
                icon: FontAwesomeIcons.apple,
                // White button on dark backgrounds, black on light (Apple HIG).
                background: isDark ? Colors.white : Colors.black,
                foreground: isDark ? Colors.black : Colors.white,
                onPressed: _busy ? null : () => _run(auth.signInWithApple),
              ),
              const SizedBox(height: 12),
            ],
            _ProviderButton(
              label: 'Sign in with Google',
              icon: FontAwesomeIcons.google,
              background: isDark ? const Color(0xFF2B2B2B) : Colors.white,
              foreground: isDark ? Colors.white : Colors.black87,
              border: isDark ? Colors.white24 : Colors.black26,
              onPressed: _busy ? null : () => _run(auth.signInWithGoogle),
            ),
            if (_busy) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.border,
  });

  final String label;
  final FaIconData icon;
  final Color background;
  final Color foreground;
  final Color? border;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: FaIcon(icon, size: 18, color: foreground),
        label: Text(
          label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: foreground,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          disabledBackgroundColor: background.withValues(alpha: 0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: border == null ? BorderSide.none : BorderSide(color: border!),
          ),
        ),
      ),
    );
  }
}

/// Full in-app account deletion flow (guideline 5.1.1(v)):
/// confirm → re-authenticate → delete data + account → confirmation.
///
/// Returns true if the account was deleted. Callers should then navigate to
/// the signed-out / onboarding state.
Future<bool> confirmAndDeleteAccount(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete account?'),
      content: const Text(
        'This permanently deletes your Burn Camp account, workouts, '
        'friends, messages and any groups you own. This cannot be undone.\n\n'
        'You will be asked to confirm your sign-in.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete account'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  final navigator = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Expanded(child: Text('Deleting your account…')),
          ],
        ),
      ),
    ),
  );

  String? error;
  try {
    await AuthService().deleteAccount();
  } on SignInCancelledException {
    error = 'cancelled';
  } catch (e) {
    debugPrint('Account deletion failed: $e');
    error = 'Could not delete your account. Please try again.';
  }

  navigator.pop(); // progress dialog
  if (!context.mounted) return error == null;

  if (error == 'cancelled') return false;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(error == null ? 'Account deleted' : 'Something went wrong'),
      content: Text(
        error ?? 'Your Burn Camp account and data have been permanently deleted.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
  return error == null;
}
