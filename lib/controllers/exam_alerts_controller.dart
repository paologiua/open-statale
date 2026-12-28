import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/services/exam_alerts_store.dart';

/// The exam sessions the student wants to be told about when registration
/// opens. They are gone after a logout.
class ExamAlerts extends AsyncNotifier<Set<ExamAlert>> {
  @override
  Future<Set<ExamAlert>> build() async {
    // Again at every login: it may be another student.
    await ref.watch(authControllerProvider.future);
    return ref.read(examAlertsStoreProvider).load();
  }

  Future<void> set(ExamAlert alert, {required bool on, DateTime? today}) async {
    final current = state.value ?? await future;
    final now = today ?? DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final next = {
      for (final a in current)
        // Those of past sessions have nothing more to say.
        if (a != alert && !(parseExamDate(a.date)?.isBefore(start) ?? false)) a,
      if (on) alert,
    };
    state = AsyncData(next);
    await ref.read(examAlertsStoreProvider).save(next);
  }
}

final examAlertsProvider = AsyncNotifierProvider<ExamAlerts, Set<ExamAlert>>(
  ExamAlerts.new,
);
