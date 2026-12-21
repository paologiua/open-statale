import 'last_exam.dart';

class CareerData {
  final int recordedExamsNumber;
  final double votesAverage;
  final LastRecordedExam lastRecordedExam;
  final double totalCfu;

  CareerData({
    required this.recordedExamsNumber,
    required this.votesAverage,
    required this.lastRecordedExam,
    required this.totalCfu,
  });

  factory CareerData.fromMap(Map<String, dynamic> map) {
    return CareerData(
      recordedExamsNumber: map['recordedExamsNumber'] ?? 0,
      votesAverage: map['votesAverage'] ?? 0.0,
      lastRecordedExam: LastRecordedExam.fromMap(map['lastRecordedExam'] ?? {}),
      totalCfu: map['totalCfu'] ?? 0.0,
    );
  }
}
