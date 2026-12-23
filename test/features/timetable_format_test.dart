import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/timetable.dart';

Lesson _lesson(int day, int hour, {bool cancelled = false}) => Lesson(
  courseId: 'A',
  courseCode: 'A',
  courseName: 'SISTEMI OPERATIVI',
  start: DateTime(2027, 1, day, hour, 30),
  end: DateTime(2027, 1, day, hour + 2, 30),
  room: 'Aula Beta',
  cancelled: cancelled,
);

void main() {
  group('timetableWords', () {
    ({String title, String message}) words(
      List<Lesson>? lessons,
      DateTime now, {
      bool? hasCourses = true,
    }) => timetableWords(lessons, hasCourses: hasCourses, now: now);

    test('counts the lessons of the day and names the next', () {
      final lessons = [_lesson(11, 8), _lesson(11, 14)];
      final morning = words(lessons, DateTime(2027, 1, 11, 7));
      expect(morning.title, 'Due lezioni oggi');
      expect(morning.message, 'Alle 08:30 Sistemi operativi, in Aula Beta.');
      final noon = words(lessons, DateTime(2027, 1, 11, 12));
      expect(noon.title, 'Ancora una lezione');
      final during = words(lessons, DateTime(2027, 1, 11, 15));
      expect(during.message, startsWith('In corso: '));
    });

    test('without lessons left, says when the next one is', () {
      final over = words([
        _lesson(11, 8),
        _lesson(12, 8),
      ], DateTime(2027, 1, 11, 20));
      expect(over.title, 'Finito per oggi');
      expect(over.message, 'Prossima: domani alle 08:30, Sistemi operativi.');
      final free = words([_lesson(18, 8)], DateTime(2027, 1, 11));
      expect(free.title, 'Oggi libero');
      expect(free.message, contains('lunedì 18 gennaio'));
    });

    test('a cancelled lesson does not count', () {
      final free = words([
        _lesson(11, 8, cancelled: true),
      ], DateTime(2027, 1, 11));
      expect(free.title, 'Oggi libero');
      expect(free.message, 'Nessuna lezione in programma.');
    });

    test('without courses invites to choose them', () {
      expect(
        words(null, DateTime(2027), hasCourses: false).message,
        startsWith('Scegli i corsi'),
      );
    });
  });

  test('freeTime', () {
    String free(int minutes) => freeTime(Duration(minutes: minutes));
    expect(free(15), '');
    expect(free(45), '45 minuti liberi');
    expect(free(60), "Un'ora libera");
    expect(free(90), "Un'ora e mezza libera");
    expect(free(120), 'Due ore libere');
    expect(free(135), 'Due ore e 15 minuti libere');
  });

  test('roomName, formatWeek and freeDays', () {
    expect(roomName('Aula Beta'), 'Beta');
    expect(roomName('Laboratorio Sigma'), 'Laboratorio Sigma');
    expect(roomName('Aula'), 'Aula');
    expect(formatWeek(DateTime(2026, 12, 28)), '28 dic – 3 gen');
    expect(formatWeek(DateTime(2027, 1, 11)), '11 – 17 gennaio');
    expect(
      freeDays([DateTime(2027, 1, 16), DateTime(2027, 1, 17)]),
      'Sabato e domenica non hai lezioni.',
    );
  });
}
