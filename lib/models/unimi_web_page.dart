/// The pages of the UniMI services the app opens in its own web view,
/// already logged in. A fixed list on purpose: the session is never handed to
/// pages read from elsewhere.
enum UnimiWebPage {
  payments('Pagamenti', 'https://studente.unimi.it/fo_pagamenti/'),
  events(
    'Iscrizioni ai laboratori',
    'https://studente.unimi.it/foIscrizioneEsami/eventi',
  ),
  examRegistration(
    'Iscrizione agli esami',
    'https://studente.unimi.it/foIscrizioneEsami/',
  );

  const UnimiWebPage(this.title, this.url);

  final String title;
  final String url;
}

/// A cookie of the single sign-on session, handed to the web view.
class SessionCookie {
  const SessionCookie({
    required this.name,
    required this.value,
    required this.domain,
    this.path = '/',
  });

  final String name;
  final String value;
  final String domain;
  final String path;
}
