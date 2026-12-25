import 'package:flutter/widgets.dart';

import '../fakes/fake_timetable_store.dart';

import 'package:flutter_test/flutter_test.dart';

import 'data.dart';
import 'scene.dart';

void main() {
  scene('lessons', (s) async {
    await s.open(CanvasSource());
    await s.nav('Lezioni');
    await s.shot('LezioniGiorno');
    await s.tap('Algoritmi e strutture dati');
    await s.shot('LezioniDettaglio');
  });
  scene('lessons-cancelled', (s) async {
    await s.open(CanvasSource());
    await s.nav('Lezioni');
    await s.tap('13');
    await s.shot('LezioniGiornoAnnullata');
    await s.tap('Ingegneria del software');
    await s.shot('LezioniDettaglioAnnullata');
  });
  scene('lessons-free', (s) async {
    await s.open(CanvasSource());
    await s.nav('Lezioni');
    await s.tap('16');
    await s.shot('LezioniGiornoLibero');
  });
  scene('lessons-week', (s) async {
    await s.open(CanvasSource());
    await s.nav('Lezioni');
    await s.tab('Settimana');
    await s.shot('LezioniSettimana');
    await s.tab('Corsi');
    await s.shot('LezioniCorsi');
    await s.t.enterText(find.byType(EditableText).hitTestable(), 'progett');
    await s.pumpAll(15);
    await s.shot('LezioniCorsiRicerca');
  });
  scene('lessons-none', (s) async {
    await s.open(
      CanvasSource()..timetableCourses = const [cGraf, cGame],
      timetable: FakeTimetableStore(),
    );
    await s.nav('Lezioni');
    await s.shot('LezioniVuoto');
  });
}
