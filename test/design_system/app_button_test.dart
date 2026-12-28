import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:open_statale/design_system/design_system.dart';

void main() {
  Future<int Function()> pump(WidgetTester tester, AppButtonSize size) async {
    var taps = 0;
    await tester.pumpWidget(
      FTheme(
        data: AppTheme.forLight,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AppButton(
              label: 'Riprova',
              icon: AppIcons.refresh,
              variant: AppButtonVariant.ghost,
              size: size,
              onPress: () => taps++,
            ),
          ),
        ),
      ),
    );
    return () => taps;
  }

  testWidgets('the small button takes taps on 44 points', (tester) async {
    final taps = await pump(tester, AppButtonSize.sm);
    final area = tester.getRect(find.byType(AppButton));
    expect(area.height, 44);
    expect(tester.getSize(find.byType(FButton)).height, 40);

    await tester.tap(find.text('Riprova'));
    expect(taps(), 1, reason: 'one tap, not one for each layer');
    // Just outside what is drawn, still on the button.
    await tester.tapAt(Offset(area.center.dx, area.bottom - 1));
    expect(taps(), 2);
    await tester.pumpAndSettle();
  });

  testWidgets('the small button reads as one button', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, AppButtonSize.sm);
    expect(find.semantics.byLabel('Riprova'), findsOne);
    handle.dispose();
  });
}
