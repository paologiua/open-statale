import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'data.dart';
import 'scene.dart';

void main() {
  Future<void> appelli(S s) async {
    await s.open(CanvasSource());
    await s.tab('Appelli');
  }

  scene('sessions-open', (s) async {
    await appelli(s);
    await s.tap('Algoritmi e strutture dati');
    await s.shot('EsamiAppelliAperti');
  });
  scene('sessions-closed', (s) async {
    await appelli(s);
    await s.tap(find.text('Mostra'));
    await s.tap('Ingegneria del software');
    await s.shot('EsamiAppelliInArrivo');
  });
  scene('sessions-booked', (s) async {
    await appelli(s);
    await s.tap('Basi di dati');
    await s.shot('EsamiAppelliIscritto');
  });
  scene('other-exams', (s) async {
    await appelli(s);
    await s.tap('Cerca un altro esame');
    await s.shot('EsamiAltri');
    await s.t.enterText(find.byType(EditableText), 'inf');
    await s.pumpAll(10);
    await s.shot('EsamiAltriRicerca');
    await s.t.enterText(find.byType(EditableText), 'xyz');
    await s.pumpAll(10);
    await s.shot('EsamiAltriNessuno');
  });
  scene('registrations', (s) async {
    await s.open(CanvasSource());
    await s.tap('I tuoi prossimi esami');
    await s.shot('EsamiIscrizioni');
    await s.tap('Ricevuta');
    await s.shot('EsamiRicevuta', isTall: false);
  });
  scene('registrations-none', (s) async {
    await s.open(CanvasSource()..registrations = const []);
    await s.tap('I tuoi prossimi esami');
    await s.shot('EsamiIscrizioniVuoto');
  });
  scene('notice', (s) async {
    await s.open(CanvasSource());
    await s.tab('Avvisi');
    await s.tap('Sessione invernale: aule e turni');
    await s.shot('HomeAvviso');
  });
}
