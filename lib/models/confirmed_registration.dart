/// An exam session the student has registered for, from "Iscrizioni
/// confermate agli esami" on studente.unimi.it. The fields after [credits]
/// come from the registration summary.
class ConfirmedRegistration {
  const ConfirmedRegistration({
    required this.code,
    required this.course,
    this.date = '',
    this.credits = '',
    this.time = '',
    this.kind = '',
    this.type = '',
    this.president = '',
    this.place = '',
    this.position = '',
    this.confirmationCode = '',
  });

  /// Code of the exam.
  final String code;
  final String course;

  /// dd/MM/yyyy.
  final String date;
  final String credits;

  /// HH:mm.
  final String time;

  /// "Scritto", "Orale"...
  final String kind;

  /// "Appello", "Prova in itinere"...
  final String type;
  final String president;
  final String place;

  /// Order of registration ("Progressivo iscrizione").
  final String position;

  /// Proof of the registration, shown by the site once it is complete.
  final String confirmationCode;

  DateTime? get day {
    final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(date);
    if (match == null) return null;
    return DateTime(
      int.parse(match.group(3)!),
      int.parse(match.group(2)!),
      int.parse(match.group(1)!),
    );
  }

  ConfirmedRegistration withSummary({
    String? date,
    String? credits,
    String? time,
    String? kind,
    String? type,
    String? president,
    String? place,
    String? position,
    String? confirmationCode,
  }) => ConfirmedRegistration(
    code: code,
    course: course,
    date: _or(date, this.date),
    credits: _or(credits, this.credits),
    time: _or(time, this.time),
    kind: _or(kind, this.kind),
    type: _or(type, this.type),
    president: _or(president, this.president),
    place: _or(place, this.place),
    position: _or(position, this.position),
    confirmationCode: _or(confirmationCode, this.confirmationCode),
  );

  static String _or(String? value, String fallback) =>
      value == null || value.isEmpty ? fallback : value;
}
