import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/widgets/grade_blocks.dart';
import 'package:open_statale/models/career_statistics.dart';
import 'package:open_statale/models/last_exam.dart';

Future<double> pumpBlocks(WidgetTester tester, int count) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: FTheme(
        data: AppTheme.forLight,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 340,
            child: GradeBlocks(
              grades: [
                GradeCount(grade: 28, count: count),
                const GradeCount(grade: 29, count: 1),
                const GradeCount(grade: 30, count: 0),
              ],
              last: LastRecordedExam(
                course: 'RETI',
                date: '15-02-2020',
                vote: '28',
              ),
            ),
          ),
        ),
      ),
    ),
  );
  expect(tester.takeException(), isNull);
  return tester.getSize(find.byType(GradeBlocks)).height;
}

void main() {
  testWidgets('many exams with the same grade do not take the screen', (
    tester,
  ) async {
    for (final count in [4, 10, 11, 25, 60]) {
      expect(await pumpBlocks(tester, count), lessThan(340));
      expect(find.text('$count'), findsOneWidget);
    }
  });

  testWidgets('names the last exam, and counts only from two', (tester) async {
    await pumpBlocks(tester, 1);
    expect(find.text('Reti'), findsOneWidget);
    expect(find.text('Ultimo voto, 15 febbraio 2020'), findsOneWidget);
    expect(find.text('1'), findsNothing);
  });
}
