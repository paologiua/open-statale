import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/features/shared/text_case.dart';

void main() {
  void check(String Function(String) write, Map<String, String> cases) {
    for (final MapEntry(key: from, value: to) in cases.entries) {
      expect(write(from), to, reason: from);
      expect(write(to), to, reason: 'already written well');
    }
  }

  test('sentenceCase writes a text of a single case', () {
    check(sentenceCase, {
      'PROVA SCRITTA': 'Prova scritta',
      'primo quadrimestre': 'Primo quadrimestre',
      'CONTR.2 RATA': 'Contr.2 rata',
      'LAB. DI FISICA': 'Lab. di fisica',
      'AULA CAMBIATA. PORTARE IL PORTATILE':
          'Aula cambiata. Portare il portatile',
      'CLASSE LM-18': 'Classe LM-18',
      'Bando ERASMUS 2026': 'Bando ERASMUS 2026',
      'https://example.org/live': 'https://example.org/live',
      'F1X-01': 'F1X-01',
      '30L': '30L',
      '': '',
    });
  });

  test('courseTitle keeps numbers, acronyms and the edition', () {
    check(courseTitle, {
      "ALGORITMI E COMPLESSITA'": 'Algoritmi e complessità',
      'SICUREZZA DELLE RETI II': 'Sicurezza delle reti II',
      'ANALISI I': 'Analisi I',
      'BASI DI DATI E SQL': 'Basi di dati e SQL',
      "STORIA DELL'ARTE": "Storia dell'arte",
      'sistemi operativi': 'Sistemi operativi',
      'Reti di Calcolatori': 'Reti di Calcolatori',
      'BASI DI DATI Ediz: Cognomi A-L': 'Basi di dati Ediz: Cognomi A-L',
    });
  });

  test('personName writes every part of a name', () {
    check(personName, {
      'CORDONE ROBERTO': 'Cordone Roberto',
      'cordone roberto': 'Cordone Roberto',
      "D'AMICO MARCO": "D'Amico Marco",
      "CESA BIANCHI NICOLO' ANTONIO": 'Cesa Bianchi Nicolò Antonio',
      'DE LUCA ANNA, ROSSI-VERDI UGO': 'De Luca Anna, Rossi-Verdi Ugo',
      'P. BOLDI': 'P. Boldi',
      'McDonald Ann': 'McDonald Ann',
      'BIANCHI ANNA, Verdi Ugo': 'Bianchi Anna, Verdi Ugo',
    });
  });

  test('placeName writes rooms and addresses', () {
    check(placeName, {
      'AULA MAGNA': 'Aula Magna',
      'AULA B2': 'Aula B2',
      'LABORATORIO DI FISICA': 'Laboratorio di Fisica',
      'VIA CELORIA 18, 20133 MILANO (MI)': 'Via Celoria 18, 20133 Milano (MI)',
      'Bs': 'Bs',
      'G12': 'G12',
    });
  });

  test('degreePath keeps the codes', () {
    check(degreePath, {
      'INFORMATICA (Classe LM-18) [FBA] CDS MAGISTRALE - insegnamenti':
          'Informatica (Classe LM-18) [FBA] CDS magistrale - insegnamenti',
      'INFORMATICA [INFO] - 1 anno': 'Informatica [INFO] - 1 anno',
    });
  });
}
