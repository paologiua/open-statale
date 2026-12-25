import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'data.dart';
import 'scene.dart';

void main() {
  Future<void> lib(S s, [CanvasSource? src]) async {
    await s.open(src ?? CanvasSource());
    await s.nav('Biblioteche');
  }

  scene('library', (s) async {
    await lib(s);
    await s.shot('BibliotechePrenotazioni');
    await s.tab('Sale');
    await s.shot('BibliotecheSale');
  });
  scene('library-none', (s) async {
    await lib(s, CanvasSource(seats: pastReservations));
    await s.shot('BibliotecheSenzaPosti');
  });
  scene('library-empty', (s) async {
    await lib(s, CanvasSource(seats: const []));
    await s.shot('BibliotecheVuoto');
  });
  scene('library-pass', (s) async {
    await lib(s, CanvasSource(seats: [passReservation, ...pastReservations]));
    await s.shot('BibliotechePassAttivo');
    await s.tap('Mostra il QR code');
    await s.shot('BibliotechePass');
  });
  scene('library-booking', (s) async {
    await lib(s);
    await s.tap('Mostra il QR code');
    await s.shot('BibliotechePrenotazione');
    await s.tap('Annulla prenotazione');
    await s.shot('BibliotecheAnnulla', isTall: false);
  });
  scene('library-pdf', (s) async {
    await lib(s, CanvasSource()..qrKnown = false);
    await s.tap('Mostra il QR code');
    await s.shot('BibliotechePrenotazioneSenzaQr');
    await s.tap('Apri il PDF con il QR code');
    await s.shot('BibliotechePdf', isTall: false);
  });
  scene('library-room', (s) async {
    await lib(s);
    await s.tab('Sale');
    await s.tap('BSGU - Diritto del Lavoro');
    await s.shot('BibliotecheSala');
    await s.tap(find.textContaining('09:00').first);
    await s.shot('BibliotecheConferma', isTall: false);
  });
  scene('library-free', (s) async {
    await lib(s);
    await s.tab('Sale');
    await s.tap('BSGU - Sala Centrale');
    await s.shot('BibliotecheSalaLibera');
  });
  scene('library-closed', (s) async {
    await lib(s);
    await s.tab('Sale');
    await s.tap('Matematica');
    await s.shot('BibliotecheSalaChiusa');
  });
}
