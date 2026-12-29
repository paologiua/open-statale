import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/services/exam_alerts_store.dart';

/// Keeps the alerts in memory.
class FakeExamAlertsStore implements ExamAlertsStore {
  FakeExamAlertsStore([Set<ExamAlert> alerts = const {}, this.owner])
    : saved = {for (final alert in alerts) alert: unknownAlertDetail};

  ExamAlertDetails saved;
  String? owner;

  @override
  Future<ExamAlertDetails> load() async => {...saved};

  @override
  Future<void> save(ExamAlertDetails alerts) async => saved = {...alerts};

  @override
  Future<void> keepFor(String username) async {
    if (owner == username) return;
    saved = {};
    owner = username;
  }

  @override
  Future<void> clear() async {
    saved = {};
    owner = null;
  }
}
