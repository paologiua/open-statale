import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/controllers/source_loader.dart';
import 'package:open_statale/models/confirmed_registration.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';

part 'exam_sessions_controller.g.dart';

/// The exams of the study plan still to take, with their sessions.
@riverpod
Future<List<PlanExam>> planExams(Ref ref) =>
    loadFromSource(ref, (source) => source.fetchPlanExams());

/// The exams of the degree course not passed yet: in the plan and not.
@riverpod
Future<({List<PlanExam> plan, List<PlanExam> others})> degreeExams(Ref ref) =>
    loadFromSource(ref, (source) => source.fetchDegreeExams());

/// The sessions of one exam, with registration window, time and place. Kept
/// until the logout once they are whole, so that opening the exam again
/// doesn't ask the site for them.
@riverpod
Future<List<ExamSession>> examSessions(Ref ref, String examCode) async {
  final link = ref.keepAlive();
  ref.listen(authControllerProvider, (_, auth) {
    if (auth.value == AuthStatus.loggedOut) link.close();
  });
  try {
    final sessions = await loadFromSource(
      ref,
      (source) => source.fetchExamSessions(examCode),
    );
    if (!sessions.every((s) => s.hasDetail)) link.close();
    return sessions;
  } catch (_) {
    link.close();
    rethrow;
  }
}

/// The exam sessions the student has registered for, with their summary.
@riverpod
Future<List<ConfirmedRegistration>> confirmedRegistrations(Ref ref) =>
    loadFromSource(ref, (source) => source.fetchConfirmedRegistrations());

/// The published results of the exams and of the intermediate tests.
@riverpod
Future<ExamResults> examResults(Ref ref) =>
    loadFromSource(ref, (source) => source.fetchExamResults());

/// The PDF receipt of a registration, downloaded while it is shown.
@riverpod
Future<Uint8List> registrationReceipt(Ref ref, String examCode, String date) =>
    loadFromSource(
      ref,
      (source) => source.fetchRegistrationReceipt(examCode, date),
    );
