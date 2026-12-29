import 'dart:async';

import 'package:open_statale/services/exam_notifier.dart';

/// Keeps the notifications in memory.
class FakeExamNotifier implements ExamNotifier {
  FakeExamNotifier({this.allowed = true, this.error});

  /// What the student answers.
  bool allowed;
  bool _asked = false;
  int askCount = 0;

  /// Thrown by every change, when not null.
  Object? error;

  List<ExamNotification> pending = const [];
  int clearCount = 0;
  final tapped = StreamController<NotifiedExam>();

  @override
  Future<bool> askPermission() async {
    askCount++;
    if (error case final error?) throw error;
    _asked = true;
    return allowed;
  }

  @override
  Future<void> replaceAll(List<ExamNotification> notifications) async {
    if (error case final error?) throw error;
    pending = _asked && allowed ? [...notifications] : const [];
  }

  /// As if the student had answered on a former day.
  void answered() => _asked = true;

  @override
  Future<void> clear() async {
    clearCount++;
    pending = const [];
  }

  @override
  Stream<NotifiedExam> get taps => tapped.stream;
}
