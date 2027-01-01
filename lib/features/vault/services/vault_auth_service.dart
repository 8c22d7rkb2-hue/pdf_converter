import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/services/external_intent_tracker.dart';

/// Standardized outcomes from an OS biometric / device-credential vault prompt.
enum VaultAuthOutcome {
  authenticated,
  failed,
  deviceNotConfigured,
}

/// Injectable authentication boundary for the Biometric Private Vault.
abstract class VaultAuthService {
  const VaultAuthService();

  Future<VaultAuthOutcome> authenticate({
    required String localizedReason,
  });
}

/// Production `local_auth` implementation wrapped inside
/// [ExternalIntentTracker.runExternalFlow] (`ExternalIntentSource.systemPermission`).
class LocalAuthVaultService extends VaultAuthService {
  LocalAuthVaultService({
    required this.intentTracker,
    LocalAuthentication? localAuthentication,
  }) : _localAuth = localAuthentication ?? LocalAuthentication();

  final ExternalIntentTracker intentTracker;
  final LocalAuthentication _localAuth;

  @override
  Future<VaultAuthOutcome> authenticate({
    required String localizedReason,
  }) {
    return intentTracker.runExternalFlow<VaultAuthOutcome>(
      ExternalIntentSource.systemPermission,
      () async {
        try {
          final canBiometrics = await _localAuth.canCheckBiometrics;
          final deviceSupported = await _localAuth.isDeviceSupported();
          if (!canBiometrics && !deviceSupported) {
            return VaultAuthOutcome.deviceNotConfigured;
          }

          final didAuthenticate = await _localAuth.authenticate(
            localizedReason: localizedReason,
            options: const AuthenticationOptions(
              biometricOnly: false,
              stickyAuth: true,
            ),
          );
          return didAuthenticate
              ? VaultAuthOutcome.authenticated
              : VaultAuthOutcome.failed;
        } on PlatformException catch (error) {
          final code = error.code.toLowerCase();
          if (code.contains('notavailable') ||
              code.contains('notenrolled') ||
              code.contains('passcodenotset')) {
            return VaultAuthOutcome.deviceNotConfigured;
          }
          return VaultAuthOutcome.failed;
        }
      },
    );
  }
}

final vaultAuthServiceProvider = Provider<VaultAuthService>((ref) {
  final tracker = ref.watch(externalIntentTrackerProvider);
  return LocalAuthVaultService(intentTracker: tracker);
});
