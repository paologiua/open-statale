import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/features/shared/formatters.dart';

void main() {
  test('degreeLabel names the degree course as people say it', () {
    expect(
      degreeLabel(
        'Corso di Laurea Magistrale',
        'Informatica (classe lm-18) (codice F94, classe LM-18 - Informatica)',
      ),
      'Laurea magistrale in Informatica',
    );
    expect(
      degreeLabel('Laurea Magistrale', 'INFORMATICA'),
      'Laurea magistrale in Informatica',
    );
    expect(
      degreeLabel('Corso di Laurea Magistrale a ciclo unico', 'Giurisprudenza'),
      'Laurea magistrale a ciclo unico in Giurisprudenza',
    );
    expect(
      degreeLabel('Corso di Laurea', 'Fisica (classe L-30)'),
      'Laurea triennale in Fisica',
    );
    expect(degreeLabel('', 'Fisica'), 'Fisica');
    expect(degreeLabel('Corso di Laurea', ''), 'Laurea triennale');
  });

  test('degreeParts splits the degree course of unimia', () {
    final parts = degreeParts(
      'Informatica (classe lm-18) (codice F94, classe LM-18 - Informatica)',
    );
    expect(parts.name, 'Informatica');
    expect(parts.degreeClass, 'LM-18');
    expect(parts.code, 'F94');

    final plain = degreeParts('INFORMATICA');
    expect(plain.name, 'Informatica');
    expect(plain.degreeClass, isEmpty);
    expect(plain.code, isEmpty);
  });

  test('shortDegreeType is a word or two', () {
    expect(shortDegreeType('Corso di Laurea Magistrale'), 'Magistrale');
    expect(shortDegreeType('Corso di Laurea'), 'Triennale');
    expect(
      shortDegreeType('Corso di Laurea Magistrale a Ciclo Unico'),
      'Ciclo unico',
    );
    expect(shortDegreeType('Dottorato di ricerca'), '');
    expect(shortDegreeType(''), '');
  });

  test('degreeTypeLabel drops "Corso di"', () {
    expect(degreeTypeLabel('Corso di Laurea Magistrale'), 'Laurea magistrale');
    expect(
      degreeTypeLabel('Corso di Laurea Magistrale a Ciclo Unico'),
      'Laurea magistrale a ciclo unico',
    );
    expect(degreeTypeLabel('Laurea Magistrale'), 'Laurea magistrale');
    expect(degreeTypeLabel(''), '');
  });

  test('daysUntil counts the days when summer time starts', () {
    final today = DateTime(2027, 3, 28);
    expect(daysUntil(DateTime(2027, 3, 29), today: today), 'Domani');
    expect(
      daysUntil(DateTime(2027, 4, 10), today: DateTime(2027, 3, 20)),
      'Tra 21 giorni',
    );
  });
}
