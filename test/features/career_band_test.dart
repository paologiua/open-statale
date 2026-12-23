import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/design_system/design_system.dart';

import '../fakes/fake_unimi_data_source.dart';
import '../widget_test.dart' show app;

void main() {
  // The font of the tests is much wider: the greeting would wrap more.
  setUpAll(() async {
    final font = FontLoader('Figtree');
    for (final weight in const ['SemiBold', 'ExtraBold']) {
      font.addFont(rootBundle.load('assets/fonts/Figtree-$weight.ttf'));
    }
    await font.load();
  });

  for (final size in const [Size(390, 844), Size(402, 874), Size(430, 932)]) {
    testWidgets('the band of Career is as tall as the one of Home at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
      await tester.pumpAndSettle();
      final home = tester.getTopLeft(find.byType(SectionTabs)).dy;
      await tester.tap(find.text('Carriera').last);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(SectionTabs)).dy, home);
    });
  }
}
