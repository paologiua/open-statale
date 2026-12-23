import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/design_system/design_system.dart';

import '../fakes/fake_unimi_data_source.dart';
import '../widget_test.dart' show app;

/// The fonts of the app: the one of the tests is wider, and the bands grow
/// with their text.
Future<void> _loadFonts() async {
  final manifest =
      json.decode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final font in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(font['family'] as String);
    for (final file in (font['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(file['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  for (final size in const [Size(360, 640), Size(390, 844), Size(430, 932)]) {
    testWidgets('the coloured bands are all as tall, $size', (tester) async {
      await tester.runAsync(_loadFonts);
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(top: 47);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(FakeUnimiDataSource(hasSavedSession: true)));
      await tester.pumpAndSettle();
      double band() =>
          tester.getTopLeft(find.byType(SectionTabs).hitTestable()).dy;

      final home = band();
      for (final tab in ['Lezioni', 'Carriera', 'Biblioteche']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        expect(band(), home, reason: tab);
      }
      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Profilo'));
      await tester.pumpAndSettle();
      expect(band(), home, reason: 'Profilo');
    });
  }
}
