import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/services/exam_alerts_store.dart';

void main() {
  const store = HiveExamAlertsStore();
  const alert = (code: 'F1X01', date: '29/03/2099');
  const detail = (
    name: 'RETI DI CALCOLATORI',
    opensOn: '01/03/2099',
    closesOn: '20/03/2099',
    outsidePlan: true,
  );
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
    await store.save({alert: detail});
    await Hive.close();
    Hive.init(dir.path);
    expect(await store.load(), {alert: detail});
  });

  test('keeps them for who set them, not for another student', () async {
    await store.keepFor('mario.rossi@studenti.unimi.it');
    await store.save({alert: detail});
    await store.keepFor(' Mario.Rossi@studenti.unimi.it');
    expect(await store.load(), {alert: detail});
    await store.keepFor('anna.verdi@studenti.unimi.it');
    expect(await store.load(), isEmpty);
  });

  test('reads those saved without their days', () async {
    await store.save({alert: detail});
    final box = await Hive.openBox<dynamic>('app_data');
    await box.put('exam_alerts', [
      ['F1X01', '29/03/2099'],
      'not an alert',
    ]);
    expect(await store.load(), {alert: unknownAlertDetail});
  });

  test('reads those saved when only the plan had bells', () async {
    await store.save({alert: detail});
    final box = await Hive.openBox<dynamic>('app_data');
    await box.put('exam_alerts', [
      [alert.code, alert.date, detail.name, detail.opensOn, detail.closesOn],
    ]);
    final read = (await store.load())[alert]!;
    expect(read.closesOn, detail.closesOn);
    expect(read.outsidePlan, isFalse);
  });

  test('forgets everything', () async {
    await store.keepFor('mario.rossi@studenti.unimi.it');
    await store.save({alert: detail});
    await store.clear();
    expect(await store.load(), isEmpty);
    expect((await Hive.openBox<dynamic>('app_data')).isEmpty, isTrue);
  });
}
