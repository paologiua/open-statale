import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_statale/services/exam_alerts_store.dart';

void main() {
  const store = HiveExamAlertsStore();
  const alert = (code: 'F1X01', date: '29/03/2099');
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('exam_alerts_store');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    dir.deleteSync(recursive: true);
  });

  test('keeps the alerts when the app is opened again', () async {
    expect(await store.load(), isEmpty);
    await store.save({alert});
    await Hive.close();
    Hive.init(dir.path);
    expect(await store.load(), {alert});
  });

  test('keeps them for who set them, not for another student', () async {
    await store.keepFor('mario.rossi@studenti.unimi.it');
    await store.save({alert});
    await store.keepFor(' Mario.Rossi@studenti.unimi.it');
    expect(await store.load(), {alert});
    await store.keepFor('anna.verdi@studenti.unimi.it');
    expect(await store.load(), isEmpty);
  });

  test('forgets everything', () async {
    await store.keepFor('mario.rossi@studenti.unimi.it');
    await store.save({alert});
    await store.clear();
    expect(await store.load(), isEmpty);
    expect((await Hive.openBox<dynamic>('app_data')).isEmpty, isTrue);
  });
}
