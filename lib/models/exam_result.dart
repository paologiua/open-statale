/// The published result of an exam, from the exam results service
/// ("Verbalizzazione Esami") on studente.unimi.it.
class ExamResult {
  const ExamResult({
    required this.code,
    required this.course,
    this.credits = '',
    this.date = '',
    this.grade = '',
    this.president = '',
    this.status = '',
    this.publishedOn = '',
  });

  final String code;
  final String course;
  final String credits;

  /// When the exam was taken, dd/MM/yyyy.
  final String date;

  /// A mark or an outcome: "30", "Respinto", "Ritirato"...
  final String grade;
  final String president;

  /// What became of the result, e.g. "Accettato il 07/03/2025 19:05". Empty
  /// for intermediate tests.
  final String status;

  /// dd/MM/yyyy.
  final String publishedOn;

  bool get hasMark => RegExp(r'^\d').hasMatch(grade);
}

/// The results of the exams and of the intermediate tests ("prove in
/// itinere"), each most recently published first.
typedef ExamResults = ({List<ExamResult> exams, List<ExamResult> intermediate});
