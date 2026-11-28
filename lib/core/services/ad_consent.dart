import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Google UMP consent flow. Ads start only once UMP allows requests.
/// Needs a published message under AdMob > Privacy & messaging.
class AdConsent {
  AdConsent._();

  static final Completer<void> _ready = Completer<void>();
  static bool _starting = false;

  /// True once the SDK is initialised and ad requests are allowed.
  static bool get isReady => _ready.isCompleted;

  /// Completes when ads may be requested. Never completes if they may not.
  static Future<void> get whenReady => _ready.future;

  static void gather() {
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((error) {
          if (error != null) debugPrint('AdConsent: ${error.message}');
        });
        await _startIfAllowed();
      },
      (error) {
        debugPrint('AdConsent: ${error.message}');
        _startIfAllowed();
      },
    );
    // Consent given in an earlier session is usable right away.
    _startIfAllowed();
  }

  static Future<void> _startIfAllowed() async {
    if (_starting || isReady) return;
    if (!await ConsentInformation.instance.canRequestAds()) return;
    if (_starting || isReady) return;
    _starting = true;
    await MobileAds.instance.initialize();
    _ready.complete();
  }

  static Future<bool> privacyOptionsRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  static Future<void> showPrivacyOptions() =>
      ConsentForm.showPrivacyOptionsForm((error) {
        if (error != null) debugPrint('AdConsent: ${error.message}');
      });
}
