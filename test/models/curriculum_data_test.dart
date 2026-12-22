import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/models/curriculum_data.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/transcript.dart';

const _whole = 'INTELLIGENT SYSTEMS FOR INDUSTRY, SUPPLY CHAIN AND ENVIRONMENT';
const _cut = 'INTELLIGENT SYSTEMS FOR INDUSTRY,  SUPPLY CHAIN AND ENVIRONMEN';

String _name(
  String course, {
  List<PlanExam> toTake = const [],
  List<String> passed = const [],
}) => withWholeNames(
  [CurriculumData(code: 'F9401', course: course, cfu: '6')],
  planExams: toTake,
  passed: [
    for (final name in passed)
      RecordedExam(
        course: name,
        sector: '',
        vote: '30',
        date: '15-02-2026',
        cfu: 6,
      ),
  ],
).single.course;

void main() {
  test('completes a cut name from the exam with the same code', () {
    expect(
      _name(
        _cut,
        toTake: const [PlanExam(code: 'F9401-', name: _whole)],
      ),
      _whole,
    );
    expect(
      _name(
        _cut,
        toTake: const [PlanExam(code: 'F9402', name: _whole)],
      ),
      _cut,
    );
  });

  test('keeps the name when the same code has an unrelated one', () {
    expect(
      _name(
        'RETI WIRELESS E MOBILI',
        toTake: const [
          PlanExam(code: 'F9401', name: 'WIRELESS AND MOBILE NETWORKS'),
        ],
      ),
      'RETI WIRELESS E MOBILI',
    );
  });

  test('completes the cut name of a passed exam from the transcript', () {
    expect(_name(_cut, passed: ['BASI DI DATI', _whole]), _whole);
  });

  test('keeps a cut name that may be of several passed exams', () {
    expect(_name(_cut, passed: ['$_whole I', '$_whole II']), _cut);
  });

  test('never completes a short name from the transcript', () {
    expect(_name('ANALISI', passed: ['ANALISI NUMERICA']), 'ANALISI');
  });

  test('keeps a long name that is whole', () {
    expect(_name(_whole, passed: [_whole, '$_whole II']), _whole);
  });
}
