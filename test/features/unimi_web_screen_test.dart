import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/features/web/unimi_web_screen.dart';
import 'package:open_statale/models/unimi_web_page.dart';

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

  test('every page of the app starts in the web view', () {
    for (final page in UnimiWebPage.values) {
      expect(
        webDestination(Uri.parse(page.url)),
        WebDestination.inApp,
        reason: page.name,
      );
    }
  });

  test('moves the UniMI services from http to https', () {
    expect(
      secureAddress(
        Uri.parse('http://studente.unimi.it/certificati/checkLogin.asp?0'),
      ),
      Uri.parse('https://studente.unimi.it/certificati/checkLogin.asp?0'),
    );
    for (final url in [
      'https://studente.unimi.it/certificati/',
      'http://www.unimi.it/',
      'http://studente.unimi.it.example.com/',
    ]) {
      expect(secureAddress(Uri.parse(url)), isNull, reason: url);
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

  test('only a page that could not be loaded is a failure', () {
    // No network, on iOS and Android.
    expect(isPageFailure(code: -1009, isForMainFrame: true), isTrue);
    expect(isPageFailure(code: -2, isForMainFrame: null), isTrue);
    // Replaced by another load, opened elsewhere, a part of the page.
    expect(isPageFailure(code: -999, isForMainFrame: true), isFalse);
    expect(isPageFailure(code: 102, isForMainFrame: true), isFalse);
    expect(isPageFailure(code: -1009, isForMainFrame: false), isFalse);
  });
}
