import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/exam_sessions/exams_section.dart';
import 'package:open_statale/features/shared/path_step.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/routes.dart';

import '../fakes/fake_unimi_data_source.dart';

void main() {
  const name =
      'ARCHITETTURA DEGLI ELABORATORI, SISTEMI OPERATIVI E PROGRAMMAZIONE '
      'CONCORRENTE E DISTRIBUITA';

  for (final scale in [1.0, 2.0]) {
    testWidgets('while it loads there are rows on the line, text $scale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 1600)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            planExamsProvider.overrideWith((_) => Completer<Never>().future),
            examResultsProvider.overrideWith((_) => Completer<Never>().future),
            degreeExamsProvider.overrideWith((_) => Completer<Never>().future),
          ],
          child: MaterialApp(
            theme: AppTheme.materialLight,
            home: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: ExamsSection(
                bookings: const [],
                pendingResults: const [],
                now: DateTime(2027, 1, 11),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      // Three above today and three below, all joined.
      final steps = tester.widgetList<PathStep>(find.byType(PathStep)).toList();
      expect(steps, hasLength(7));
      expect(
        [for (final s in steps) s.above],
        [
          null,
          ...List.filled(3, PathLine.toDo),
          ...List.filled(3, PathLine.done),
        ],
      );
      expect(
        [for (final s in steps) s.below],
        [
          ...List.filled(3, PathLine.toDo),
          ...List.filled(3, PathLine.done),
          null,
        ],
      );
      expect(find.bySemanticsLabel('Carico gli appelli'), findsOneWidget);
      expect(find.bySemanticsLabel('Carico gli esiti'), findsOneWidget);
    });
  }

  for (final dark in [false, true]) {
    for (final scale in [1.0, 1.6, 2.0]) {
      testWidgets('the exams and their search fit at 320, text $scale, '
          'dark $dark', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 640)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);

        final source = FakeUnimiDataSource(hasSavedSession: true)
          ..planExams = const [
            ...samplePlanExams,
            PlanExam(
              code: 'F1X07',
              name: name,
              sessions: [
                ExamSession(
                  date: '10/02/2099',
                  kind: 'SCRITTO E ORALE',
                  canRegister: true,
                ),
              ],
            ),
          ];
        await tester.pumpWidget(
          ProviderScope(
            overrides: [unimiDataSourceProvider.overrideWithValue(source)],
            child: MaterialApp(
              theme: dark ? AppTheme.materialDark : AppTheme.materialLight,
              builder: (_, child) => FTheme(
                data: dark ? AppTheme.forDark : AppTheme.forLight,
                child: child!,
              ),
              routes: routes,
              home: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: ExamsSection(
                  bookings: const [
                    ExamBooking(
                      course: name,
                      date: '20/01/2099',
                      time: '09:30',
                      place: 'AULA MAGNA',
                    ),
                  ],
                  pendingResults: const [(course: name, grade: '30L')],
                  now: DateTime(2027, 1, 11),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Iscritto'), findsOneWidget);
        expect(find.text('30L'), findsOneWidget);

        await tester.ensureVisible(find.text('Cerca un altro esame'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cerca un altro esame'));
        await tester.pumpAndSettle();
        // With the keyboard open.
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        await tester.enterText(find.byType(EditableText), 'architettura');
        await tester.pumpAndSettle();
        expect(find.text('Nel tuo piano di studi (1)'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the exams not yet open are a stroke until asked for', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..planExams = const [
        PlanExam(
          code: 'A',
          name: 'ALGORITMI',
          sessions: [ExamSession(date: '10/02/2099', canRegister: true)],
        ),
        PlanExam(
          code: 'R',
          name: 'RETI',
          sessions: [ExamSession(date: '20/02/2099', kind: 'SCRITTO')],
        ),
        PlanExam(
          code: 'S',
          name: 'SICUREZZA',
          sessions: [ExamSession(date: '25/02/2099', kind: 'ORALE')],
        ),
      ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [unimiDataSourceProvider.overrideWithValue(source)],
        child: MaterialApp(
          theme: AppTheme.materialLight,
          builder: (_, child) => FTheme(data: AppTheme.forLight, child: child!),
          home: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: ExamsSection(
              bookings: const [],
              pendingResults: const [],
              now: DateTime(2027, 1, 11),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Algoritmi'), findsOneWidget);
    expect(find.text('Reti'), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp('^Sicurezza, .*; Reti, 20 febbraio 2099')),
      findsOneWidget,
    );
    // One after the other, they are one stroke.
    expect(find.byType(PathTick), findsOneWidget);
    expect(find.text('2 appelli aprono più avanti'), findsOneWidget);

    await tester.tap(find.text('Mostra'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.text('Reti'), findsOneWidget);
    expect(find.text('Sicurezza'), findsOneWidget);
    expect(find.byType(PathTick), findsNothing);
    expect(find.text('2 appelli aprono più avanti'), findsOneWidget);

    await tester.tap(find.text('Nascondi'));
    await tester.pumpAndSettle();
    expect(find.text('Reti'), findsNothing);
    expect(find.text('Mostra'), findsOneWidget);
    semantics.dispose();
  });
}
