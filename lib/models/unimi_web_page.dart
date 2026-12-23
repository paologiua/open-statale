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
  ),
  selfCertifications(
    'Autocertificazioni',
    'https://studente.unimi.it/autocertificati/',
  ),
  certificates(
    'Certificati',
    'https://studente.unimi.it/certificati/wick/checkLogin.asp',
  ),
  grants(
    'Borse, alloggi e mense',
    'https://studente.unimi.it/dirittoallostudio/checkLogin.asp',
  ),
  partTime(
    'Iscrizione part-time',
    'https://studente.unimi.it/dptime/client/checkLogin.asp',
  ),
  healthCare(
    'Assistenza sanitaria',
    'https://studente.unimi.it/assSanitaria/checkLogin.jsp',
  ),
  studentJobs(
    'Collaborazioni studentesche',
    'https://studente.unimi.it/sifa_collaborazioni/checkLogin.asp',
  ),
  erasmus(
    'Domanda Erasmus+',
    'https://studente.unimi.it/erasmus-domanda/checkLogin.asp',
  ),
  blockCard('Blocca la carta', 'https://studente.unimi.it/foBloccoCarta/');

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
