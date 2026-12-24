import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/services/timetable_store.dart';

void main() {
  const store = HiveTimetableStore();
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('timetable_store');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    dir.deleteSync(recursive: true);
  });

  test('keeps the choices of each student apart', () async {
    await store.saveSelection('1', const TimetableSelection(hidden: {'a'}));
    await store.saveSelection('2', const TimetableSelection(hidden: {'b'}));
    expect((await store.loadSelection('1')).hidden, {'a'});
    expect((await store.loadSelection('2')).hidden, {'b'});
    expect((await store.loadSelection('3')).hidden, isEmpty);
  });

  test('gives the choices saved for the device to one student only', () async {
    final box = await Hive.openBox<dynamic>('app_data');
    await box.put('timetable_selection', {
      'extra': <Object>[],
      'hidden': ['a'],
    });
    expect((await store.loadSelection('1')).hidden, {'a'});
    expect((await store.loadSelection('2')).hidden, isEmpty);
    expect((await store.loadSelection('1')).hidden, {'a'});
  });

  test('forgets the student and the lessons, not the choices', () async {
    await store.saveSelection('1', const TimetableSelection(hidden: {'a'}));
    await store.saveStudent('1');
    expect(await store.loadStudent(), '1');
    await store.saveLessons([]);
    expect(await store.loadLessons(), isNotNull);
    await store.forgetStudent();
    expect(await store.loadLessons(), isNull);
    expect(await store.loadStudent(), isNull);
    expect((await store.loadSelection('1')).hidden, {'a'});
  });
}
