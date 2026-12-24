import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/design_system/design_system.dart';

void main() {
  for (final (name, theme, color, icons) in [
    ('light page', AppTheme.materialLight, null, SystemUiOverlayStyle.dark),
    ('dark page', AppTheme.materialDark, null, SystemUiOverlayStyle.light),
    (
      'light band on a dark page',
      AppTheme.materialDark,
      const Color(0xFFCFE3FF),
      SystemUiOverlayStyle.dark,
    ),
  ]) {
    testWidgets('the status bar can be read on a $name', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Align(
            alignment: Alignment.topCenter,
            child: BandHeader(color: color, title: 'Altri esami'),
          ),
        ),
      );
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.descendant(
          of: find.byType(BandHeader),
          matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        ),
      );
      expect(region.value.statusBarBrightness, icons.statusBarBrightness);
      expect(
        region.value.statusBarIconBrightness,
        icons.statusBarIconBrightness,
      );
    });
  }
}
