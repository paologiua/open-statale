import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/statistics/statistics_screen.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/transcript.dart';

import '../fakes/fake_unimi_data_source.dart';

Widget app({Transcript? transcript, double textScale = 1}) => ProviderScope(
  overrides: [
    unimiDataSourceProvider.overrideWithValue(
      FakeUnimiDataSource(
        hasSavedSession: true,
        student: StudentData(
          profile: sampleStudent.profile,
          curriculum: sampleStudent.curriculum,
          career: sampleStudent.career,
          transcript: transcript ?? sampleStudent.transcript,
        ),
      ),
    ),
  ],
  child: MaterialApp(
    theme: AppTheme.materialLight,
    home: MediaQuery.withClampedTextScaling(
      minScaleFactor: textScale,
      maxScaleFactor: textScale,
      child: FTheme(data: AppTheme.forLight, child: const StatisticsScreen()),
    ),
  ),
);

void main() {
  testWidgets('shows the latest exam, then the one tapped on the chart', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Voto 30 e lode · 15-02-2026'), findsOneWidget);
    expect(find.text('28,20'), findsOneWidget);

    final chart = find.byType(TrendChart).first;
    await tester.tapAt(tester.getRect(chart).centerLeft + const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(find.text('Voto 27 · 20-01-2026'), findsOneWidget);
    expect(find.text('27,00'), findsOneWidget);

    await tester.drag(chart, const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Voto 30 e lode · 15-02-2026'), findsOneWidget);
  });

  testWidgets('screen readers move along the chart', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final chart = find.semantics.byLabel('Andamento della media ponderata');
    tester.semantics.decrease(chart);
    await tester.pumpAndSettle();
    expect(find.text('Voto 27 · 20-01-2026'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('says when the official average is different', (tester) async {
    await tester.pumpWidget(
      app(
        transcript: Transcript(
          exams: sampleStudent.transcript.exams,
          weightedAverage: 28.6,
          totalCfu: 15,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('ufficiale è 28,60'), findsOneWidget);
  });

  testWidgets('fits a small phone with big text and a single exam', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        textScale: 1.3,
        transcript: const Transcript(
          exams: [
            RecordedExam(
              course: 'PROGRAMMAZIONE',
              sector: 'INF/01',
              vote: '18',
              date: '20-01-2026',
              cfu: 12,
            ),
          ],
          weightedAverage: 18,
          totalCfu: 12,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Crediti per settore'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('is friendly without exams', (tester) async {
    await tester.pumpWidget(app(transcript: Transcript.empty));
    await tester.pumpAndSettle();
    expect(find.text('Ancora nessun dato'), findsOneWidget);
  });
}
