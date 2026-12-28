import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/diagnostics/issue_report.dart';
import 'package:open_statale/features/report/report_screen.dart';
import 'package:open_statale/main.dart';
import 'package:open_statale/services/issue_reporter.dart';

import '../fakes/fake_issue_reporter.dart';

Widget themed(Widget child) => MaterialApp(
  theme: AppTheme.materialLight,
  home: FTheme(data: AppTheme.forLight, child: child),
);

class _ThrowingReporter extends FakeIssueReporter {
  @override
  Future<SentReport> send(IssueReport report) async => throw TypeError();
}

Widget reportHost(
  FakeIssueReporter reporter, {
  DiagnosticEvent? event,
  DiagnosticsLog? log,
}) => ProviderScope(
  retry: noRetry,
  overrides: [
    issueReporterProvider.overrideWithValue(reporter),
    currentAppInfoProvider.overrideWith(
      (ref) async => const AppInfo(version: '1.0.0 (1)', system: 'ios 18.2'),
    ),
  ],
  child: MaterialApp(
    theme: AppTheme.materialLight,
    builder: (context, child) => FTheme(data: AppTheme.forLight, child: child!),
    onGenerateRoute: (_) => MaterialPageRoute(
      settings: RouteSettings(arguments: event),
      builder: (_) => ReportScreen(log: log ?? DiagnosticsLog()),
    ),
  ),
);

/// The page's own list, not the text field's.
final page = find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

void main() {
  group('error state', () {
    testWidgets('offers no report outside an ErrorReporting', (tester) async {
      await tester.pumpWidget(themed(ErrorState(onRetry: () {})));
      await tester.pumpAndSettle();
      expect(find.text('Segnala il problema'), findsNothing);
    });

    testWidgets('reports the error it shows', (tester) async {
      Object? reported;
      final error = StateError('boom');
      await tester.pumpWidget(
        themed(
          ErrorReporting(
            canReport: (_) => true,
            onReport: (_, e) => reported = e,
            child: ErrorState(onRetry: () {}, error: error),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Segnala il problema'));
      await tester.pumpAndSettle();
      expect(reported, same(error));
    });

    testWidgets('not when it is not worth it', (tester) async {
      await tester.pumpWidget(
        themed(
          ErrorReporting(
            canReport: (_) => false,
            onReport: (_, _) {},
            child: ErrorState(onRetry: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Segnala il problema'), findsNothing);
    });
  });

  group('report screen', () {
    final event = DiagnosticEvent(
      time: DateTime(2026, 12, 28, 10),
      kind: DiagnosticKind.parse,
      where: 'parseEvents',
      type: 'FormatException',
      message: 'Unknown events table',
    );

    testWidgets('by hand, asks what happened', (tester) async {
      final reporter = FakeIssueReporter();
      await tester.pumpWidget(reportHost(reporter));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Invia'));
      await tester.pumpAndSettle();
      expect(find.text('Scrivi cosa è successo'), findsOneWidget);
      expect(reporter.sent, isEmpty);
    });

    testWidgets('sends what the preview shows', (tester) async {
      final reporter = FakeIssueReporter();
      await tester.pumpWidget(reportHost(reporter, event: event));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Apro i laboratori');
      await tester.pumpAndSettle();

      // Open from the start: nothing goes without being shown.
      final preview = composeReport(
        description: 'Apro i laboratori',
        app: const AppInfo(version: '1.0.0 (1)', system: 'ios 18.2'),
        event: event,
      );
      expect(find.text('[Report] ${preview.title}'), findsOneWidget);
      expect(find.text(preview.body.trimRight()), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Invia'),
        200,
        scrollable: page,
      );
      await tester.tap(find.text('Invia'));
      await tester.pumpAndSettle();
      expect(reporter.sent.single.body, preview.body);
      expect(reporter.sent.single.automatic, isTrue);
      expect(find.text('Grazie!'), findsOneWidget);
    });

    testWidgets('sends what was shown, not what came after', (tester) async {
      final reporter = FakeIssueReporter();
      final log = DiagnosticsLog();
      await tester.pumpWidget(reportHost(reporter, event: event, log: log));
      await tester.pumpAndSettle();
      log.record(
        DiagnosticKind.provider,
        where: 'laterProvider',
        error: StateError('later'),
      );
      await tester.tap(find.text('Invia'));
      await tester.pumpAndSettle();
      expect(reporter.sent.single.body, isNot(contains('laterProvider')));
    });

    testWidgets('any failure says so', (tester) async {
      await tester.pumpWidget(reportHost(_ThrowingReporter(), event: event));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Invia'));
      await tester.pumpAndSettle();
      expect(
        find.text('Non riesco a inviare la segnalazione. Riprova più tardi.'),
        findsOneWidget,
      );
    });

    testWidgets('says why it could not send', (tester) async {
      final reporter = FakeIssueReporter(failure: 'Nessuna rete');
      await tester.pumpWidget(reportHost(reporter, event: event));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Invia'),
        200,
        scrollable: page,
      );
      await tester.tap(find.text('Invia'));
      await tester.pumpAndSettle();
      expect(find.text('Nessuna rete'), findsOneWidget);
    });
  });
}
