class CurriculumData {
  final String code;
  final String course;
  final String cfu;

  CurriculumData({required this.code, required this.course, required this.cfu});

  factory CurriculumData.fromMap(Map<String, String> map) {
    return CurriculumData(
      code: map['code'] ?? '',
      course: map['course'] ?? '',
      cfu: map['cfu'] ?? '',
    );
  }
}
