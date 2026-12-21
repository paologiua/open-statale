/// An exam session the student has registered for.
class ExamBooking {
  const ExamBooking({
    required this.course,
    this.date = '',
    this.time = '',
    this.place = '',
    this.teacher = '',
    this.position = '',
  });

  final String course;

  /// dd/MM/yyyy, as shown by unimia. Empty when only the name is known.
  final String date;

  /// HH:mm, empty if unknown.
  final String time;
  final String place;
  final String teacher;

  /// Position in the list of registered students.
  final String position;

  /// The session day, or null if [date] is missing or unreadable.
  DateTime? get day {
    final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(date);
    if (match == null) return null;
    return DateTime(
      int.parse(match.group(3)!),
      int.parse(match.group(2)!),
      int.parse(match.group(1)!),
    );
  }
}
