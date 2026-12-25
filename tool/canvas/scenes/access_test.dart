import 'package:flutter/widgets.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/design_system/design_system.dart';

import '../fakes/fake_unimi_data_source.dart';
import '../fakes/fake_app_lock.dart';

import 'package:flutter_test/flutter_test.dart';

import 'data.dart';
import 'scene.dart';

class _Slow extends CanvasSource {
  @override
  Future<bool> restoreSession() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    return true;
  }
}

void main() {
  scene('splash', (s) async {
    await s.open(_Slow(), settle: false);
    await s.pumpAll(6);
    await s.shot('AccessoSplash', isTall: false);
    await s.pumpAll(15);
    await s.shot('AccessoSplashAttesa', isTall: false);
    await s.pumpAll(30);
  });
  scene('login', (s) async {
    await s.open(CanvasSource(signedIn: false));
    await s.shot('AccessoLogin');
    final fields = find.byType(EditableText);
    await s.t.enterText(fields.at(0), 'marta.rinaldi');
    await s.t.enterText(fields.at(1), 'sbagliata1');
    await s.pumpAll(5);
    await s.tap('Accedi', last: true);
    await s.pumpAll();
    await s.shot('AccessoLoginErrore');
  });
  scene('lock', (s) async {
    await s.open(
      CanvasSource(),
      credentials: remembered(),
      unlocker: faceId(ok: false),
      lock: FakeAppLockStore(true),
    );
    await s.shot('AccessoBlocco', isTall: false);
  });
  scene('unchecked', (s) async {
    await s.open(CanvasSource()..restoreError = StateError('offline'));
    await s.shot('AccessoNonVerificato', isTall: false);
  });
}
