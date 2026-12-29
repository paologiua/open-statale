import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/home/widgets/todo_cards.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/models/exam_session.dart';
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

  const session = ExamSession(
    date: '20/02/2027',
    canRegister: true,
    closesOn: '08/02/2027',
  );
  const plan = PlanExam(code: 'F1X01', name: name);
  const exam = (exam: plan, sessions: [session]);
  const twice = (exam: plan, sessions: [session, session]);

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

        for (final (results, opened) in [
          ([result('30L')], [exam]),
          ([result('Idoneo')], <OpenExam>[]),
          (
            [result('28', pending: true), result('Respinto', failed: true)],
            [twice, exam, exam],
          ),
          ([result('Respinto', failed: true)], [twice]),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? AppTheme.materialDark : AppTheme.materialLight,
              home: SingleChildScrollView(
                child: TodoCards(
                  results: results,
                  opened: opened,
                  fees: sampleStudent.fees,
                  now: now,
                  onOpenResults: () {},
                ),
              ),
            ),
          );
          // The first card alone, as wide as the page, and the row below it.
          final sheet = tester.getSize(find.byType(SheetCard));
          expect(sheet.width, 320 - 48);
          expect(sheet.height, greaterThanOrEqualTo(SheetCard.minHeight));
          expect(find.byType(BellCard), findsNothing);
          expect(find.byType(StubCard), findsNothing);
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
                publishedDay: now,
              ),
            ],
            opened: const [],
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
            opened: const [],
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

  group('the row of the others', () {
    final opens = <String>[];
    Future<void> show(
      WidgetTester tester, {
      List<HomeResult> results = const [],
      List<OpenExam> opened = const [],
      bool fees = true,
      double scale = 1,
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
          theme: AppTheme.materialLight,
          builder: (context, child) =>
              FTheme(data: AppTheme.forLight, child: child!),
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            builder: (_) {
              if (settings.name != '/') {
                opens.add(switch (settings.arguments) {
                  ExamSessionsArgs(:final exam) => exam.code,
                  _ => settings.name!,
                });
                return const SizedBox();
              }
              return SingleChildScrollView(
                child: TodoCards(
                  results: results,
                  opened: opened,
                  fees: fees ? sampleStudent.fees : Fees.empty,
                  now: now,
                  onOpenResults: () => opens.add('results'),
                ),
              );
            },
          ),
        ),
      );
    }

    const other = (
      exam: PlanExam(code: 'F1X02', name: 'CRITTOGRAFIA'),
      sessions: [session],
    );

    testWidgets('is not there with one thing', (tester) async {
      await show(tester);
      expect(find.byType(StubCard), findsOneWidget);
      expect(find.byType(MoreRow), findsNothing);
    });

    testWidgets('opens the only other one', (tester) async {
      await show(tester, results: [result('24')], opened: [other], fees: false);
      expect(find.text("Un'altra cosa da fare"), findsOneWidget);
      expect(find.text('Iscrizione a Crittografia'), findsOneWidget);
      await tester.tap(find.byType(MoreRow));
      await tester.pumpAndSettle();
      expect(opens, ['F1X02']);
    });

    test('has the cards in miniature, the third is always a sheet', () {
      expect(othersInMiniature([], fees: true), [MiniCard.ticket]);
      expect(othersInMiniature([other], fees: false), [MiniCard.plain]);
      expect(othersInMiniature([other], fees: true), [
        MiniCard.ticket,
        MiniCard.plain,
      ]);
      expect(othersInMiniature([other, twice, other], fees: true), [
        MiniCard.ticket,
        MiniCard.plain,
        MiniCard.sheet,
      ]);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('shows the cards of several, text $scale', (tester) async {
        await show(
          tester,
          results: [result('24')],
          opened: [twice, other],
          scale: scale,
        );
        expect(find.text('Altre 3 cose da fare'), findsOneWidget);
        expect(
          find.byType(MiniCards),
          scale == 1 ? findsOneWidget : findsNothing,
        );
        expect(find.text('Tasse e 2 iscrizioni'), findsOneWidget);
        await tester.ensureVisible(find.byType(MoreRow));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(MoreRow));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(StubCard), findsOneWidget);
        final bells = tester.widgetList<BellCard>(find.byType(BellCard));
        expect([for (final b in bells) b.stacked], [true, false]);
        final card = find.widgetWithText(BellCard, 'Crittografia');
        await tester.ensureVisible(card);
        await tester.pumpAndSettle();
        await tester.tap(card);
        await tester.pumpAndSettle();
        // The panel is closed: the way back is Home.
        expect(opens, ['F1X02']);
        expect(find.byType(BellCard, skipOffstage: false), findsNothing);
      });
    }
  });
}
