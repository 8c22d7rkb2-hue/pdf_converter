import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Immutable legal & support attribution resolved strictly per target platform.
///
/// Per `SPEC_LOCK.md`:
/// - Android (`TargetPlatform.android`): Publisher `"ArcaGames"`,
///   Support Email `"mohamedwooous@gmail.com"`, Copyright `"© 2026 ArcaGames"`.
/// - iOS (`TargetPlatform.iOS` and non-Android host test fallback):
///   Publisher `"Hassan Attia"`, Support Email `null` (hidden in UI),
///   Copyright `"© 2026 Hassan Attia"`.
@immutable
class AppLegalIdentity {
  const AppLegalIdentity({
    required this.platform,
    required this.publisherName,
    required this.copyrightFooter,
    this.supportEmail,
  });

  final TargetPlatform platform;
  final String publisherName;
  final String? supportEmail;
  final String copyrightFooter;

  bool get hasSupportEmail =>
      supportEmail != null && supportEmail!.trim().isNotEmpty;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppLegalIdentity &&
        other.platform == platform &&
        other.publisherName == publisherName &&
        other.supportEmail == supportEmail &&
        other.copyrightFooter == copyrightFooter;
  }

  @override
  int get hashCode =>
      Object.hash(platform, publisherName, supportEmail, copyrightFooter);
}

/// Strict platform-isolated legal metadata resolver.
abstract final class AppLegalConfig {
  static const String privacyPolicyUrl =
      'https://sorastudioad.blogspot.com/2026/12/pdf-converter-signer-privacy-policy.html';
  static const String appleStandardEulaUrl =
      'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';

  static const String _androidPublisher = 'ArcaGames';
  static const String _androidSupportEmail = 'mohamedwooous@gmail.com';
  static const String _androidCopyright = '© 2026 ArcaGames';

  static const String _iosPublisher = 'Hassan Attia';
  static const String _iosCopyright = '© 2026 Hassan Attia';

  /// Resolves platform legal identity using [platformOverride] when supplied,
  /// otherwise falling back to [defaultTargetPlatform].
  static AppLegalIdentity resolve({TargetPlatform? platformOverride}) {
    final effectivePlatform = platformOverride ?? defaultTargetPlatform;
    if (effectivePlatform == TargetPlatform.android) {
      return const AppLegalIdentity(
        platform: TargetPlatform.android,
        publisherName: _androidPublisher,
        supportEmail: _androidSupportEmail,
        copyrightFooter: _androidCopyright,
      );
    }
    return AppLegalIdentity(
      platform: effectivePlatform,
      publisherName: _iosPublisher,
      supportEmail: null,
      copyrightFooter: _iosCopyright,
    );
  }
}

/// Optional platform override hook for deterministic unit and widget tests.
final targetPlatformOverrideProvider = Provider<TargetPlatform?>((ref) => null);

/// Riverpod provider exposing the active platform's [AppLegalIdentity].
final appLegalIdentityProvider = Provider<AppLegalIdentity>((ref) {
  final override = ref.watch(targetPlatformOverrideProvider);
  return AppLegalConfig.resolve(platformOverride: override);
});
