import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:open_statale/models/exam_session.dart';

/// Keeps on the device the exam sessions the student wants to be told about
/// when registration opens. Replaceable in tests.
abstract interface class ExamAlertsStore {
  Future<ExamAlertDetails> load();
  Future<void> save(ExamAlertDetails alerts);

  /// Called at each login: the alerts stay if [username] is who set them,
  /// whose session had only expired.
  Future<void> keepFor(String username);

  /// Forgets the alerts and whose they are.
  Future<void> clear();
}

class HiveExamAlertsStore implements ExamAlertsStore {
  const HiveExamAlertsStore();

  static const _box = 'app_data';
  static const _key = 'exam_alerts';
  static const _ownerKey = 'exam_alerts_owner';

  @override
  Future<ExamAlertDetails> load() async {
    final value = (await Hive.openBox(_box)).get(_key);
    return {
      if (value is List)
        for (final alert in value)
          if (alert case [
            final String code,
            final String date,
            // Missing in those saved by the first version.
            ...final detail,
          ])
            (code: code, date: date): switch (detail) {
              [
                final String name,
                final String opensOn,
                final String closesOn,
                // Missing in those saved when only the plan had bells.
                ...final rest,
              ] =>
                (
                  name: name,
                  opensOn: opensOn,
                  closesOn: closesOn,
                  outsidePlan: rest.firstOrNull == true,
                ),
              _ => unknownAlertDetail,
            },
    };
  }

  @override
  Future<void> save(ExamAlertDetails alerts) async =>
      (await Hive.openBox(_box)).put(_key, [
        for (final MapEntry(key: alert, value: detail) in alerts.entries)
          [
            alert.code,
            alert.date,
            detail.name,
            detail.opensOn,
            detail.closesOn,
            detail.outsidePlan,
          ],
      ]);

  @override
  Future<void> keepFor(String username) async {
    final box = await Hive.openBox(_box);
    final owner = username.trim().toLowerCase();
    if (box.get(_ownerKey) == owner) return;
    await box.delete(_key);
    await box.put(_ownerKey, owner);
  }

  @override
  Future<void> clear() async =>
      (await Hive.openBox(_box)).deleteAll([_key, _ownerKey]);
}

// Declared by hand like favoriteLibrariesStoreProvider.
final examAlertsStoreProvider = Provider<ExamAlertsStore>(
  (ref) => const HiveExamAlertsStore(),
);
