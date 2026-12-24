import 'package:intl/intl.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/curriculum_data.dart';

final _average = NumberFormat('0.00', 'it');
final _integerish = NumberFormat('0.#', 'it');

/// 27.4 → "27,40"; 0 → "—" (no recorded exams yet).
String formatAverage(double value) => value <= 0 ? '—' : _average.format(value);

/// 42.0 → "42"; 7.5 → "7,5".
String formatCfu(double value) => _integerish.format(value);

/// The CFU of a course in the study plan, 0 if unreadable.
double cfuOf(CurriculumData course) =>
    double.tryParse(course.cfu.replaceAll(',', '.').trim()) ?? 0;

/// Total CFU of the study plan.
double plannedCfu(List<CurriculumData> curriculum) =>
    curriculum.fold(0, (sum, course) => sum + cfuOf(course));

/// The first name, for a friendly greeting.
String firstName(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  return parts.isEmpty || parts.first.isEmpty ? '' : personName(parts.first);
}

final _euro = NumberFormat.currency(locale: 'it', symbol: '€');
final _euroWhole = NumberFormat.currency(
  locale: 'it',
  symbol: '€',
  decimalDigits: 0,
);

/// 200 → "200 €"; 12.5 → "12,50 €".
String formatEuro(double value) =>
    (value == value.roundToDouble() ? _euroWhole : _euro).format(value);

/// How far [day] is from [today], for exam countdowns: "Oggi", "Domani",
/// "Tra 5 giorni", or "" once it has passed.
String daysUntil(DateTime day, {DateTime? today}) {
  final now = today ?? DateTime.now();
  // In UTC every day has 24 hours, also when summer time starts.
  final days = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  return switch (days) {
    < 0 => '',
    0 => 'Oggi',
    1 => 'Domani',
    _ => 'Tra $days giorni',
  };
}

/// unimia's "Tipo di corso" without "Corso di", in sentence case: "Corso
/// di Laurea Magistrale" → "Laurea magistrale".
String degreeTypeLabel(String degreeType) {
  final type = degreeType.trim().replaceFirst(
    RegExp(r'^corso\s+di\s+', caseSensitive: false),
    '',
  );
  if (type.isEmpty) return '';
  return type[0].toUpperCase() + type.substring(1).toLowerCase();
}

/// unimia's "Tipo di corso" in a word or two: "Magistrale", "Triennale",
/// "Ciclo unico". "" for the others.
String shortDegreeType(String degreeType) {
  final type = degreeType.toLowerCase();
  if (type.contains('ciclo unico')) return 'Ciclo unico';
  if (type.contains('magistrale') || type.contains('specialistica')) {
    return 'Magistrale';
  }
  return type.contains('laurea') ? 'Triennale' : '';
}

/// The parts of unimia's "Corso": "Informatica (classe lm-18) (codice F94,
/// classe LM-18 - Informatica)" → name "Informatica", class "LM-18", code
/// "F94". Parts it doesn't say are "".
({String name, String degreeClass, String code}) degreeParts(String degree) {
  final name = sentenceCase(degree.split('(').first);
  final degreeClass = RegExp(
    r'classe\s+([a-z]+\s*-\s*\d+)',
    caseSensitive: false,
  ).firstMatch(degree)?.group(1)?.toUpperCase().replaceAll(' ', '');
  final code = RegExp(
    r'codice\s+([a-z0-9]+)',
    caseSensitive: false,
  ).firstMatch(degree)?.group(1)?.toUpperCase();
  return (name: name, degreeClass: degreeClass ?? '', code: code ?? '');
}

/// The degree course as people say it, from unimia's "Tipo di corso" and
/// "Corso": ("Corso di Laurea Magistrale", "Informatica (classe lm-18)
/// (codice F94, …)") → "Laurea magistrale in Informatica". The class and
/// code in brackets are left out.
String degreeLabel(String degreeType, String degree) {
  final name = degreeParts(degree).name;
  final type = degreeType.toLowerCase();
  final kind = type.contains('ciclo unico')
      ? 'Laurea magistrale a ciclo unico'
      : type.contains('magistrale') || type.contains('specialistica')
      ? 'Laurea magistrale'
      : type.contains('laurea')
      ? 'Laurea triennale'
      : '';
  if (name.isEmpty) return kind;
  return kind.isEmpty ? name : '$kind in $name';
}
