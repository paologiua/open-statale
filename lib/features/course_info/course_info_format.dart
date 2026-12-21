import 'package:open_statale/features/timetable/timetable_format.dart';

/// A course name as people write it: in sentence case when it is all
/// capitals, with the accents the university systems write as apostrophes
/// ("ALGORITMI E COMPLESSITA'" → "Algoritmi e complessità").
String prettyCourseName(String name) => withAccents(courseTitle(name));

/// "complessita'" → "complessità": a vowel followed by an apostrophe at
/// the end of a word is an accented vowel. Elisions ("dell'arte") stay.
String withAccents(String text) {
  const accents = {
    'a': 'à', 'e': 'è', 'i': 'ì', 'o': 'ò', 'u': 'ù', //
    'A': 'À', 'E': 'È', 'I': 'Ì', 'O': 'Ò', 'U': 'Ù',
  };
  return text.replaceAllMapped(
    RegExp(r"(?<=\w)([aeiouAEIOU])'(?=[\s.,;:)]|$)"),
    (m) => accents[m.group(1)]!,
  );
}
