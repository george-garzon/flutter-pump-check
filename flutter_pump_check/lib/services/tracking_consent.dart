import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// App Tracking Transparency + ads bootstrap (App Store guideline 5.1.2(i)).
///
/// The ATT prompt is shown before the Mobile Ads SDK is initialized and before
/// any ad request is made, so no IDFA is collected without permission.
class TrackingConsent {
  const TrackingConsent._();

  /// Flips to true once ATT has been resolved and MobileAds is initialized.
  /// Ad widgets must wait for this before loading.
  static final adsReady = ValueNotifier<bool>(false);

  static bool get supportsMobileAds {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  static bool _started = false;

  /// Call once after the first frame (the app must be in the foreground for
  /// iOS to show the ATT dialog).
  static Future<void> requestThenInitAds() async {
    if (_started || !supportsMobileAds) return;
    _started = true;

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        final status = await AppTrackingTransparency.trackingAuthorizationStatus;
        if (status == TrackingStatus.notDetermined) {
          // Short delay so the prompt is not swallowed during app launch.
          await Future<void>.delayed(const Duration(milliseconds: 600));
          await AppTrackingTransparency.requestTrackingAuthorization();
        }
      } catch (e) {
        debugPrint('ATT request failed: $e');
      }
    }

    try {
      await MobileAds.instance.initialize();
    } catch (e) {
      debugPrint('MobileAds init failed: $e');
    }
    adsReady.value = true;
  }
}
