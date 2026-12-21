/// One exam recorded in the student's career (the "libretto").
class RecordedExam {
  const RecordedExam({
    required this.course,
    required this.sector,
    required this.vote,
    required this.date,
    required this.cfu,
  });

  final String course;

  /// Scientific-disciplinary sector, e.g. "INF/01".
  final String sector;

  /// As shown by unimia: "28", "30L", or a pass mark like "APPR".
  final String vote;

  /// dd-MM-yyyy, as shown by unimia.
  final String date;
  final double cfu;

  /// The grade out of 30, or null for exams without a numeric grade.
  int? get grade =>
      int.tryParse(RegExp(r'^\d+').firstMatch(vote.trim())?.group(0) ?? '');

  /// The day of [date], or null if unreadable.
  DateTime? get day {
    final m = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$').firstMatch(date.trim());
    if (m == null) return null;
    return DateTime(
      int.parse(m.group(3)!),
      int.parse(m.group(2)!),
      int.parse(m.group(1)!),
    );
  }

  bool get cumLaude =>
      RegExp(r'^30\s*(L|e\s*lode)', caseSensitive: false).hasMatch(vote.trim());
}

/// The exams recorded in the study plan, with the official weighted average.
class Transcript {
  const Transcript({
    required this.exams,
    required this.weightedAverage,
    required this.totalCfu,
  });

  static const empty = Transcript(exams: [], weightedAverage: 0, totalCfu: 0);

  final List<RecordedExam> exams;

  /// Weighted by CFU, including the extra points given by the course rules.
  final double weightedAverage;

  /// CFU of the exams in [exams].
  final double totalCfu;

  /// Starting grade for the degree, out of 110: the weighted average scaled.
  double get graduationBase => weightedAverage * 110 / 30;
}
