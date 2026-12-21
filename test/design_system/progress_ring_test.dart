import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/design_system/design_system.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.materialLight,
  home: FTheme(
    data: AppTheme.forLight,
    child: Center(child: child),
  ),
);

void main() {
  testWidgets('announces its label and percentage', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      host(const ProgressRing(value: 0.42, semanticLabel: 'CFU')),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('CFU'), findsOneWidget);
    expect(tester.getSemantics(find.byType(ProgressRing)).value, '42%');
    semantics.dispose();
  });

  testWidgets('clamps values outside 0–1 and shows its centre', (tester) async {
    await tester.pumpWidget(
      host(
        const ProgressRing(
          value: 1.7,
          semanticLabel: 'CFU',
          center: Text('170'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('170'), findsOneWidget);
    expect(tester.getSemantics(find.byType(ProgressRing)).value, '100%');
  });
}
