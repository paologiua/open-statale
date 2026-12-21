import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/features/web/unimi_web_screen.dart';

void main() {
  test('keeps the UniMI services, CAS and pagoPA in the web view', () {
    for (final url in [
      'https://studente.unimi.it/fo_pagamenti/checkLogin.asp?0',
      'https://cas.unimi.it/authorize?service=x',
      'https://checkout.pagopa.it/',
      'about:blank',
    ]) {
      expect(webDestination(Uri.parse(url)), WebDestination.inApp, reason: url);
    }
  });

  test('sends every other site to the browser', () {
    for (final url in [
      'https://www.unimi.it/it/node/359',
      'http://studente.unimi.it/fo_pagamenti/',
      'https://studente.unimi.it.example.com/',
      'https://fakepagopa.it/',
      'mailto:informastudenti@unimi.it',
    ]) {
      expect(
        webDestination(Uri.parse(url)),
        WebDestination.external,
        reason: url,
      );
    }
  });
}
