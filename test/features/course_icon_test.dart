import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/timetable/course_icon.dart';

void main() {
  test('reads the subject in the name', () {
    for (final (name, icon) in [
      ('BASI DI DATI', SubjectIcons.databases),
      ('Reti di calcolatori', SubjectIcons.networks),
      ('Reti neurali e deep learning', SubjectIcons.intelligence),
      ('Algoritmi e complessità', SubjectIcons.algorithms),
      ('ARTIFICIAL INTELLIGENCE', SubjectIcons.intelligence),
      ("Diritto dell'economia", SubjectIcons.law),
      ("Storia dell'arte medievale", SubjectIcons.art),
      ('Chimica organica', SubjectIcons.chemistry),
      ('Fisica 1', SubjectIcons.physics),
      ('Lingua inglese', SubjectIcons.languages),
      ('Biochimica', SubjectIcons.chemistry),
    ]) {
      expect(courseIcon(name), same(icon), reason: name);
    }
  });

  test('words match from their start only', () {
    // "secreti", "partecipata" do not talk about networks or art.
    expect(courseIcon('Atti secreti'), same(SubjectIcons.generic));
    expect(courseIcon('Cura partecipata'), same(SubjectIcons.generic));
  });

  test('falls back on the sector, then on a book', () {
    expect(courseIcon('Laboratorio', sector: 'INF/01'), SubjectIcons.computing);
    expect(courseIcon('Seminario', sector: 'GIUR-01/A'), SubjectIcons.law);
    expect(courseIcon('Seminario', sector: 'XYZ/99'), SubjectIcons.generic);
    expect(courseIcon('Prova finale'), SubjectIcons.generic);
    // The name says more than the sector.
    expect(
      courseIcon('Basi di dati', sector: 'INF/01'),
      SubjectIcons.databases,
    );
  });
}
