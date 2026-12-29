import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/widgets/todo_cards.dart';
import 'package:open_statale/features/report/report_screen.dart';
import 'package:open_statale/models/career_data.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/models/profile_data.dart';
import 'package:open_statale/models/student_data.dart';

import '../fakes/fake_unimi_data_source.dart';
import '../widget_test.dart' show app;

/// What is read when the portal shows only the name.
StudentData _partial() => StudentData(
  profile: ProfileData.fromMap({'name': 'Mario Rossi'}),
  curriculum: const [],
  career: CareerData.fromMap(const {}),
  fees: Fees.unavailable,
  problem: StateError('Home page without personal data, fees'),
);

void main() {
  Future<FakeUnimiDataSource> open(WidgetTester tester) async {
    final source = FakeUnimiDataSource(
      hasSavedSession: true,
      student: _partial(),
    );
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();
    return source;
  }

  Future<void> scrollTo(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
  }

  testWidgets('Home says that the fees are missing and opens them', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Niente in programma'), findsNothing);
    expect(find.byType(StubCard), findsNothing);
    await scrollTo(tester, find.byType(FeesUnavailableRow));
    await tester.tap(find.text('Tasse non disponibili'));
    await tester.pumpAndSettle();
    expect(find.text('Nessuna tassa'), findsNothing);
    for (final label in ['Vedi sul sito', 'Riprova', 'Segnala il problema']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('trying again shows the fees once they are back', (tester) async {
    final source = await open(tester);
    await scrollTo(tester, find.byType(FeesUnavailableRow));
    await tester.tap(find.text('Tasse non disponibili'));
    await tester.pumpAndSettle();

    final before = source.fetchCount;
    await scrollTo(tester, find.text('Riprova'));
    await tester.tap(find.text('Riprova'));
    await tester.pumpAndSettle();
    expect(source.fetchCount, before + 1);
    expect(find.text('Riprova'), findsOneWidget);

    source.student = sampleStudent;
    await tester.tap(find.text('Riprova'));
    await tester.pumpAndSettle();
    expect(find.text('Tasse non disponibili'), findsNothing);
    expect(find.text('Paga'), findsOneWidget);
  });

  testWidgets('the personal data keep the name and offer a report', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dati'));
    await tester.pumpAndSettle();
    expect(find.text('Nome e cognome'), findsOneWidget);
    expect(find.text('—'), findsNothing);
    expect(find.text('Altri dati non disponibili'), findsOneWidget);
    expect(find.text('Vedi sul sito'), findsNothing);
    await scrollTo(tester, find.text('Segnala il problema'));
    await tester.tap(find.text('Segnala il problema'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportScreen), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('fits at 320, text $scale', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await open(tester);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).last,
      );
      navigator.pushNamed('/fees');
      await tester.pumpAndSettle();
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await scrollTo(tester, find.text('Segnala il problema'));
      expect(find.text('Segnala il problema').hitTestable(), findsOneWidget);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
