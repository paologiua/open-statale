import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:open_statale/design_system/design_system.dart';

Widget _host() => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: FTheme(
      data: AppTheme.forLight,
      child: const SingleChildScrollView(
        child: IllustratedHero(
          title: 'Ciao,\nehm',
          loading: true,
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
}
