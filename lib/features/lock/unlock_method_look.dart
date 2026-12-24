import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/services/device_unlocker.dart';

extension UnlockMethodLook on UnlockMethod {
  /// After "con" or "userai".
  String get label => switch (this) {
    UnlockMethod.faceId => 'Face ID',
    UnlockMethod.touchId => 'Touch ID',
    UnlockMethod.biometrics => 'impronta o volto',
    UnlockMethod.passcode => 'il codice del telefono',
  };

  IconData get icon => switch (this) {
    UnlockMethod.faceId => AppIcons.faceId,
    UnlockMethod.touchId || UnlockMethod.biometrics => AppIcons.fingerprint,
    UnlockMethod.passcode => AppIcons.lock,
  };
}
