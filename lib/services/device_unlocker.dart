import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

/// How the owner of the device proves who they are.
enum UnlockMethod {
  faceId,
  touchId,

  /// Android doesn't say whether it is the face or the fingerprint.
  biometrics,

  /// The code of the device: no biometrics, or locked after too many tries.
  passcode,
}

/// Asks the device to recognise its owner. Replaceable in tests.
abstract interface class DeviceUnlocker {
  /// Null if the device has no lock of its own.
  Future<UnlockMethod?> method();

  /// With the biometrics, or the code of the device when they fail. True
  /// also when the device no longer has any lock: there is nothing to ask.
  Future<bool> unlock();
}

class LocalAuthUnlocker implements DeviceUnlocker {
  const LocalAuthUnlocker();

  static final _auth = LocalAuthentication();

  @override
  Future<UnlockMethod?> method() async {
    try {
      if (!await _auth.isDeviceSupported()) return null;
      final types = await _auth.getAvailableBiometrics();
      if (types.isEmpty) return UnlockMethod.passcode;
      if (defaultTargetPlatform != TargetPlatform.iOS) {
        return UnlockMethod.biometrics;
      }
      return types.contains(BiometricType.face)
          ? UnlockMethod.faceId
          : UnlockMethod.touchId;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> unlock() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Conferma che sei tu',
        authMessages: const [
          AndroidAuthMessages(signInTitle: 'openStatale', signInHint: ''),
        ],
        // The face is enough, without a button to press after it.
        sensitiveTransaction: false,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException catch (error) {
      return error.code == LocalAuthExceptionCode.noCredentialsSet;
    } catch (_) {
      return false;
    }
  }
}

/// Declared by hand, like the other services replaced in tests.
final deviceUnlockerProvider = Provider<DeviceUnlocker>(
  (ref) => const LocalAuthUnlocker(),
);
