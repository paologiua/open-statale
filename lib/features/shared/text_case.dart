/// The university systems write much of their text all in capitals, or all in
/// small letters, with apostrophes for the accents. These write it as people
/// do. Text that already mixes the two is only given its accents.
library;

const _accents = {
  'a': 'à', 'e': 'è', 'i': 'ì', 'o': 'ò', 'u': 'ù', //
  'A': 'À', 'E': 'È', 'I': 'Ì', 'O': 'Ò', 'U': 'Ù',
};

/// "complessita'" → "complessità": a vowel followed by an apostrophe at
/// the end of a word is an accented vowel. Elisions ("dell'arte") stay.
String withAccents(String text) => text.replaceAllMapped(
  RegExp(r"(?<=\w)([aeiouAEIOU])'(?=[\s.,;:)]|$)"),
  (m) => _accents[m.group(1)]!,
);

const _letter = 'A-Za-zÀ-ÖØ-öø-ÿ';
/// With the number of a code: "LM-18".
final _word = RegExp('[${_letter}0-9]+(?:-[0-9]+)?');

/// Stay in capitals in a text all in capitals. Only those that aren't also
/// Italian words.
const _acronyms = {
  'CFU', 'CLIL', 'DNA', 'GIS', 'GPU', 'HPC', 'ICT', 'INPS', 'IOT', //
  'ISEE', 'MAV', 'OFA', 'RNA', 'SQL', 'UML', 'XML',
};

/// Small in a name of a place, unless first.
const _particles = {
  'a', 'ai', 'al', 'alla', 'alle', 'con', 'da', 'dal', 'dalla', 'dei', //
  'degli', 'del', 'dell', 'della', 'delle', 'dello', 'di', 'e', 'ed', 'in',
  'la', 'le', 'lo', 'per', 'sul', 'sulla',
};

bool _allCapitals(String text) =>
    text == text.toUpperCase() && text != text.toLowerCase();

/// Neither addresses nor codes, which have their own way to be written.
bool _oneCase(String text) =>
    text.length > 3 &&
    !text.contains('@') &&
    !text.contains('://') &&
    text.toUpperCase() != text.toLowerCase() &&
    (text == text.toUpperCase() || text == text.toLowerCase());

/// Codes ("LM-18", "B2") and Roman numbers ("II").
bool _keepsCapitals(String word) =>
    word.contains(RegExp('[0-9]')) ||
    _acronyms.contains(word) ||
    RegExp(r'^(?=..)X{0,3}(IX|IV|V?I{0,3})$').hasMatch(word);

String _capital(String word) =>
    word.isEmpty ? word : word[0].toUpperCase() + word.substring(1);

/// "PROVA SCRITTA II" → "Prova scritta II", "primo semestre" → "Primo
/// semestre". It can't know the proper names in a text all in capitals.
String sentenceCase(String text) {
  final t = withAccents(text.trim());
  if (!_oneCase(t)) return t;
  final capitals = _allCapitals(t);
  final words = _word.allMatches(t).toList();
  final out = StringBuffer();
  var end = 0;
  for (final (i, m) in words.indexed) {
    final before = t.substring(end, m.start);
    final word = m.group(0)!;
    // Not after a short word, which may be cut: "LAB. DI FISICA".
    final starts =
        i == 0 ||
        (before.contains(RegExp(r'[.!?]\s')) &&
            words[i - 1].group(0)!.length > 4);
    // "ANALISI I", "GRUPPO A".
    final lastLetter = i > 0 && i == words.length - 1 && word.length == 1;
    out
      ..write(before)
      ..write(
        capitals && (_keepsCapitals(word) || lastLetter)
            ? word
            : starts
            ? _capital(word.toLowerCase())
            : word.toLowerCase(),
      );
    end = m.end;
  }
  out.write(t.substring(end));
  return out.toString();
}

/// "ALGORITMI E COMPLESSITA'" → "Algoritmi e complessità". The timetable
/// adds the edition in its own case: "BASI DI DATI Ediz: Cognomi A-L".
String courseTitle(String name) {
  final edition = RegExp(r'\s+Ediz').firstMatch(name);
  if (edition == null) return sentenceCase(name);
  return sentenceCase(name.substring(0, edition.start)) +
      withAccents(name.substring(edition.start).trimRight());
}

/// "D'AMICO NICOLO', DE LUCA ANNA" → "D'Amico Nicolò, De Luca Anna".
String personName(String name) => [
  for (final person in withAccents(name.trim()).split(','))
    _oneCase(person.trim())
        ? person.toLowerCase().replaceAllMapped(
            RegExp('[$_letter]+'),
            (m) => _capital(m.group(0)!),
          )
        : person,
].join(',');

/// "VIA CELORIA 18, 20133 MILANO (MI)" → "Via Celoria 18, 20133 Milano
/// (MI)".
String placeName(String place) {
  final t = withAccents(place.trim());
  if (!_oneCase(t)) return t;
  final capitals = _allCapitals(t);
  return t.replaceAllMapped(_word, (m) {
    final word = m.group(0)!;
    final lower = word.toLowerCase();
    final province =
        word.length == 2 &&
        m.start > 0 &&
        t[m.start - 1] == '(' &&
        m.end < t.length &&
        t[m.end] == ')';
    if (province) return word.toUpperCase();
    if (capitals && _keepsCapitals(word)) return word;
    if (m.start > 0 && _particles.contains(lower)) return lower;
    return _capital(lower);
  });
}

/// "INFORMATICA (Classe LM-18) [FBA] CDS MAGISTRALE - unico" →
/// "Informatica (Classe LM-18) [FBA] CDS magistrale - unico": the timetable
/// mixes words in capitals with codes, which are shorter or in brackets.
String degreePath(String path) => _capital(
  withAccents(path.trim()).replaceAllMapped(
    RegExp('\\[[^\\]]*\\]|(?<![$_letter])[A-ZÀ-Ý]{4,}(?![${_letter}0-9])'),
    (m) =>
        m.group(0)!.startsWith('[') ? m.group(0)! : m.group(0)!.toLowerCase(),
  ),
);
