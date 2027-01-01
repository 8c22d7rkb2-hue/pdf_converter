import 'package:flutter/foundation.dart';

/// Brand-neutral AdMob Ad Unit configuration for `com.scanbinder.pdfconverter`.
///
/// Enforces two strict guardrails:
/// 1. **App Open + Interstitial ONLY** — ZERO Banner ad units anywhere.
/// 2. **Debug / Non-Release Account Shield** — Always returns official Google
///    test Ad Unit IDs whenever `!kReleaseMode`, and serves live Production
///    Ad Unit IDs strictly when `kReleaseMode == true`.
abstract final class AdUnitConfig {
  // Official Google Test Ad Unit IDs (served strictly whenever !kReleaseMode)
  static const String androidTestAppOpenId =
      'ca-app-pub-3940256099942544/9257395921';
  static const String androidTestInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String iosTestAppOpenId =
      'ca-app-pub-3940256099942544/5575463023';
  static const String iosTestInterstitialId =
      'ca-app-pub-3940256099942544/4411468910';

  // Production AdMob App IDs & Ad Unit IDs
  static const String androidProdAppId =
      'ca-app-pub-7700041399481940~9124067464';
  static const String androidProdAppOpenId =
      'ca-app-pub-7700041399481940/6577795176';
  static const String androidProdInterstitialId =
      'ca-app-pub-7700041399481940/4412506697';

  static const String iosProdAppId =
      'ca-app-pub-7700041399481940~6721265408';
  static const String iosProdAppOpenId =
      'ca-app-pub-7700041399481940/9377747120';
  static const String iosProdInterstitialId =
      'ca-app-pub-7700041399481940/6807424107';

  // Optional --dart-define overrides defaulting to live Production Ad Unit IDs
  static const String _envAndroidAppOpen = String.fromEnvironment(
    'ADMOB_ANDROID_APP_OPEN_ID',
    defaultValue: androidProdAppOpenId,
  );
  static const String _envAndroidInterstitial = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL_ID',
    defaultValue: androidProdInterstitialId,
  );
  static const String _envIosAppOpen = String.fromEnvironment(
    'ADMOB_IOS_APP_OPEN_ID',
    defaultValue: iosProdAppOpenId,
  );
  static const String _envIosInterstitial = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL_ID',
    defaultValue: iosProdInterstitialId,
  );

  static String appOpenAdUnitId({
    TargetPlatform? platformOverride,
    bool? releaseModeOverride,
  }) {
    final platform = platformOverride ?? defaultTargetPlatform;
    final isRelease = releaseModeOverride ?? kReleaseMode;
    if (platform == TargetPlatform.android) {
      if (isRelease && _envAndroidAppOpen.trim().isNotEmpty) {
        return _envAndroidAppOpen.trim();
      }
      return androidTestAppOpenId;
    }
    if (isRelease && _envIosAppOpen.trim().isNotEmpty) {
      return _envIosAppOpen.trim();
    }
    return iosTestAppOpenId;
  }

  static String interstitialAdUnitId({
    TargetPlatform? platformOverride,
    bool? releaseModeOverride,
  }) {
    final platform = platformOverride ?? defaultTargetPlatform;
    final isRelease = releaseModeOverride ?? kReleaseMode;
    if (platform == TargetPlatform.android) {
      if (isRelease && _envAndroidInterstitial.trim().isNotEmpty) {
        return _envAndroidInterstitial.trim();
      }
      return androidTestInterstitialId;
    }
    if (isRelease && _envIosInterstitial.trim().isNotEmpty) {
      return _envIosInterstitial.trim();
    }
    return iosTestInterstitialId;
  }
}
