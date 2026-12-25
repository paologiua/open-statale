import 'package:flutter_test/flutter_test.dart';

import 'data.dart';
import 'scene.dart';

void main() {
  scene('career', (s) async {
    await s.open(CanvasSource());
    await s.nav('Carriera');
    await s.shot('CarrieraPanoramica');
    await s.tab('Libretto');
    await s.shot('CarrieraLibretto');
  });
  scene('career-new', (s) async {
    await s.open(CanvasSource(who: student(fresh: true)));
    await s.nav('Carriera');
    await s.shot('CarrieraInizio');
    await s.tab('Libretto');
    await s.shot('CarrieraLibrettoInizio');
  });
}
