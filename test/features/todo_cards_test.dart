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
    DateTime? deadline,
  }) => (
    course: name,
    grade: grade,
    pending: pending,
    failed: failed,
    recording: false,
    publishedDay: pending ? null : now,
    deadline: deadline,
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
          [result('24'), result('Respinto', failed: true)],
          [result('24'), result('25'), result('26')],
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
          // The first card alone, as wide as the page, and the row below it.
          final waits = results.first.pending;
          final card = tester.getSize(
            find.byType(waits ? SheetCard : StubCard),
          );
          expect(card.width, 320 - 48);
          expect(card.height, greaterThanOrEqualTo(SheetCard.minHeight));
          expect(find.byType(waits ? StubCard : SheetCard), findsNothing);
          expect(tester.getSize(find.byType(MoreRow)).width, 320 - 48);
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
                recording: false,
                publishedDay: now,
                deadline: null,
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

  group('the fees', () {
    final opens = <String>[];
    Future<void> show(
      WidgetTester tester, {
      List<HomeResult> results = const [],
      required Fees fees,
      double scale = 1,
      bool dark = false,
    }) async {
      opens.clear();
      tester.view
        ..physicalSize = const Size(320, 1200)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.materialDark : AppTheme.materialLight,
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            builder: (_) {
              if (settings.name != '/') {
                opens.add(settings.name!);
                return const SizedBox();
              }
              return SingleChildScrollView(
                child: TodoCards(
                  results: results,
                  fees: fees,
                  now: now,
                  onOpenResults: () => opens.add('results'),
                ),
              );
            },
          ),
        ),
      );
    }

    test('are needed also when the portal leaves them out', () {
      expect(TodoCards.isNeeded(const [], Fees.empty), isFalse);
      expect(TodoCards.isNeeded(const [], Fees.unavailable), isTrue);
      expect(TodoCards.isNeeded(const [], sampleStudent.fees), isTrue);
      expect(TodoCards.isNeeded([result('24')], Fees.empty), isTrue);
    });

    testWidgets('alone are the card', (tester) async {
      await show(tester, fees: sampleStudent.fees);
      expect(find.byType(MoreRow), findsNothing);
      expect(find.text('Tasse da pagare'), findsOneWidget);
      await tester.tap(find.byType(StubCard));
      await tester.pumpAndSettle();
      expect(opens, ['/fees']);
    });

    for (final (fees, title) in [
      (sampleStudent.fees, 'Tasse da pagare'),
      (Fees.unavailable, 'Tasse non disponibili'),
    ]) {
      testWidgets('with a result are a row: $title', (tester) async {
        await show(tester, results: [result('24', pending: true)], fees: fees);
        expect(find.byType(StubCard), findsNothing);
        expect(find.byType(MiniTicket), findsOneWidget);
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(opens, ['/fees']);

        // Only the words when they are large.
        await show(
          tester,
          results: [result('24', pending: true)],
          fees: fees,
          scale: 2,
        );
        expect(find.byType(MiniTicket), findsNothing);
      });
    }

    testWidgets('due first are the card, the results the row', (tester) async {
      final results = [
        result('28', pending: true, deadline: DateTime(2027, 2, 10)),
        result('26'),
      ];
      await show(tester, results: results, fees: sampleStudent.fees);
      expect(find.byType(StubCard), findsOneWidget);
      expect(find.text('2 esiti, uno da accettare'), findsOneWidget);
      // The long name is cut, not the grade.
      for (final grade in [', 28', ', 26']) {
        expect(tester.getRect(find.text(grade)).right, lessThan(320 - 24));
      }
      final mini = tester.widget<MiniSheet>(find.byType(MiniSheet));
      expect(mini.tint, AppColors.light.violet);
      expect(mini.behind, AppColors.light.sky);
      await tester.tap(find.byType(MoreRow));
      expect(opens, ['results']);
    });

    for (final scale in [1.0, 1.6, 2.0]) {
      testWidgets('are a torn ticket when missing, text $scale', (
        tester,
      ) async {
        for (final dark in [false, true]) {
          await show(tester, fees: Fees.unavailable, scale: scale, dark: dark);
          expect(tester.takeException(), isNull);
          expect(find.text('Non disponibili'), findsOneWidget);
          final size = tester.getSize(find.byType(StubCard));
          expect(size.width, 320 - 48);
          expect(size.height, greaterThanOrEqualTo(SheetCard.minHeight));
        }
        await tester.tap(find.byType(StubCard));
        await tester.pumpAndSettle();
        expect(opens.toSet(), {'/fees'});
      });
    }
  });
}
