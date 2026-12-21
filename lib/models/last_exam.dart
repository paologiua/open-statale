class LastRecordedExam {
  final String course;
  final String date;
  final String vote;

  LastRecordedExam({
    required this.course,
    required this.date,
    required this.vote,
  });

  factory LastRecordedExam.fromMap(Map<String, dynamic> map) {
    return LastRecordedExam(
      course: map['course'] ?? '',
      date: map['date'] ?? '',
      vote: map['vote'] ?? '',
    );
  }
}
