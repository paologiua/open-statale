import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:open_statale/design_system/design_system.dart';

Widget _host({bool appears = false, bool still = false}) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: MediaQueryData(size: const Size(390, 844), disableAnimations: still),
    child: FTheme(
      data: AppTheme.forLight,
      child: SingleChildScrollView(
        child: IllustratedHero(
          title: 'Ciao,\nehm',
          loading: !appears,
          appears: appears,
          message: 'Un messaggio.',
          drawing: AppDrawing.sittingReading,
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a screen reader only hears that it is loading', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host());
    expect(find.bySemanticsLabel('Caricamento'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('ehm|messaggio')), findsNothing);
    handle.dispose();
  });

  double opacity(WidgetTester tester, String text) => tester
      .widgetList<FadeTransition>(
        find.ancestor(
          of: find.text(text),
          matching: find.byType(FadeTransition),
        ),
      )
      .fold(1, (all, fade) => all * fade.opacity.value);

  testWidgets('the name and the message come in, the greeting stays', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host());
    final waiting = tester.getRect(find.text('Un messaggio.'));

    await tester.pumpWidget(_host(appears: true));
    expect(opacity(tester, 'Ciao,'), 1);
    expect(opacity(tester, 'ehm'), 0);
    expect(opacity(tester, 'Un messaggio.'), 0);

    await tester.pumpAndSettle();
    expect(opacity(tester, 'ehm'), 1);
    expect(opacity(tester, 'Un messaggio.'), 1);
    // Nothing moves from the wait to what has loaded.
    expect(tester.getRect(find.text('Un messaggio.')), waiting);
    expect(find.bySemanticsLabel('Ciao,\nehm'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('with reduced motion they are there at once', (tester) async {
    await tester.pumpWidget(_host(appears: true, still: true));
    expect(opacity(tester, 'ehm'), 1);
    expect(opacity(tester, 'Un messaggio.'), 1);
  });
}
