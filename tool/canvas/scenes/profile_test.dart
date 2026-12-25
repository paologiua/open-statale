import 'package:flutter/widgets.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

import '../fakes/fake_app_lock.dart';

import 'package:flutter_test/flutter_test.dart';

import 'data.dart';
import 'scene.dart';

void main() {
  Future<void> profile(S s, {Fees fee = fees}) async {
    await s.open(
      CanvasSource(who: student(fee: fee)),
      credentials: remembered(),
      unlocker: faceId(),
      lock: FakeAppLockStore(true),
    );
    await s.label(r'^Profilo$');
  }

  scene('profile', (s) async {
    await profile(s);
    await s.shot('ProfiloPanoramica');
    await s.scroll(420);
    await s.shot('ProfiloScorrimento', isTall: false);
    await s.scroll(-2000);
    await s.tab('Dati');
    await s.shot('ProfiloDati');
    await s.tab('Tasse');
    await s.shot('ProfiloTasse');
    await s.tab('Servizi');
    await s.shot('ProfiloServizi');
  });
  scene('profile-theme', (s) async {
    await profile(s);
    await s.tap('Tema');
    await s.shot('ProfiloTema', isTall: false);
  });
  scene('profile-card', (s) async {
    await profile(s);
    await s.tap('Blocca la carta');
    await s.shot('ProfiloBloccaCarta', isTall: false);
  });
  for (final (n, f) in [
    ('Piu', feesMany),
    ('Pagate', feesPaid),
    ('Nessuna', Fees.empty),
  ]) {
    scene('profile-fees-$n', (s) async {
      await profile(s, fee: f);
      await s.tab('Tasse');
      await s.shot('ProfiloTasse$n');
    });
  }
}
