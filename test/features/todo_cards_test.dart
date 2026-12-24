import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/home/widgets/todo_cards.dart';
import 'package:open_statale/models/fees.dart';

import '../fakes/fake_unimi_data_source.dart';

void main() {
  final now = DateTime(2027, 1, 11);
  const name =
      'Architettura degli elaboratori, sistemi operativi e programmazione '
      'concorrente e distribuita';
  HomeResult result(
    String grade, {
    bool pending = false,
    bool failed = false,
  }) => (
    course: name,
    grade: grade,
    pending: pending,
    failed: failed,
    publishedDay: pending ? null : now,
  );

  for (final dark in [false, true]) {
    for (final scale in [1.0, 1.6, 2.0]) {
      testWidgets('the cards fit at 320, text $scale, dark $dark', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(320, 1200)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);

        for (final results in [
          [result('30L')],
          [result('Idoneo')],
          [result('28', pending: true), result('Respinto', failed: true)],
          [result('Respinto', failed: true)],
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? AppTheme.materialDark : AppTheme.materialLight,
              home: SingleChildScrollView(
                child: TodoCards(
                  results: results,
                  fees: sampleStudent.fees,
                  now: now,
                  onOpenResults: () {},
                ),
              ),
            ),
          );
          final sheet = tester.getSize(find.byType(SheetCard));
          expect(
            sheet,
            tester.getSize(find.byType(StubCard, skipOffstage: false)),
          );
          expect(sheet.width, lessThan(272));
          expect(sheet.height, greaterThanOrEqualTo(SheetCard.minHeight));
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets('a word for a grade does not make the card taller', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.materialLight,
        home: SingleChildScrollView(
          child: TodoCards(
            results: [
              (
                course: 'Inglese',
                grade: 'Idoneo',
                pending: false,
                failed: false,
                publishedDay: now,
              ),
            ],
            fees: Fees.empty,
            now: now,
            onOpenResults: () {},
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(SheetCard)).height, SheetCard.minHeight);
  });

  testWidgets('a failed exam is an arrow to try again on peach', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.materialLight,
        home: SingleChildScrollView(
          child: TodoCards(
            results: [result('Respinto', failed: true)],
            fees: Fees.empty,
            now: now,
            onOpenResults: () {},
          ),
        ),
      ),
    );
    final sheet = tester.widget<SheetCard>(find.byType(SheetCard));
    expect(sheet.icon, AppIcons.retake);
    expect(sheet.tint, AppColors.light.peach);
    expect(find.text('Respinto, pubblicato oggi'), findsOneWidget);
  });
}
