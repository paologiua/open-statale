import 'profile_data.dart';
import 'curriculum_data.dart';
import 'career_data.dart';
import 'exam_booking.dart';
import 'fees.dart';
import 'notice.dart';
import 'student_status.dart';
import 'transcript.dart';

class StudentData {
  final ProfileData profile;
  final List<CurriculumData> curriculum;
  final CareerData career;
  final Transcript transcript;
  final List<ExamBooking> bookings;
  final StudentStatus status;
  final Fees fees;
  final List<Notice> notices;

  /// Which parts the portal answered without, for a problem report. Null when
  /// they are all there.
  final Object? problem;

  StudentData({
    required this.profile,
    required this.curriculum,
    required this.career,
    this.transcript = Transcript.empty,
    this.bookings = const [],
    this.status = StudentStatus.empty,
    this.fees = Fees.empty,
    this.notices = const [],
    this.problem,
  });

  /// The official weighted average when the transcript has it, otherwise the
  /// plain average from the home page.
  double get average =>
      hasWeightedAverage ? transcript.weightedAverage : career.votesAverage;

  /// CFU earned out of those of the study plan. unimia's total also counts
  /// what is outside the plan: it is used only without a plan, or when the
  /// recorded exams there should be are missing from the page.
  double get earnedCfu {
    final missing = transcript.exams.isEmpty && career.recordedExamsNumber > 0;
    return curriculum.isEmpty || missing
        ? career.totalCfu
        : transcript.totalCfu;
  }

  bool get hasWeightedAverage => transcript.weightedAverage > 0;

  factory StudentData.fromMap(Map<String, dynamic> map) {
    return StudentData(
      profile: ProfileData.fromMap(map['profile'] ?? {}),
      curriculum: (map['curriculum'] as List)
          .map((item) => CurriculumData.fromMap(item))
          .toList(),
      career: CareerData.fromMap(map['career'] ?? {}),
    );
  }
}
