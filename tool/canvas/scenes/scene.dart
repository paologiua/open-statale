import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/design_system/components/band_page.dart';
import 'package:open_statale/services/device_unlocker.dart';

import '../fakes/fake_app_lock.dart';
import '../fakes/fake_credential_store.dart';
import '../fakes/fake_exam_alerts_store.dart';
import '../fakes/fake_favorite_libraries_store.dart';
import '../fakes/fake_theme_mode_store.dart';
import '../fakes/fake_timetable_store.dart';
import '../fakes/fake_unimi_data_source.dart';
import '../widget_test.dart' show app;
import 'capture.dart';
import 'data.dart';

bool _fonts = false;
Future<void> loadFonts() async {
  if (_fonts) return;
  _fonts = true;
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

const phone = Size(390, 844);

class S {
  S(this.t, this.dark);
  final WidgetTester t;
  final bool dark;
  Widget? _child;
  Size size = phone;

  Future<void> pumpAll([int n = 40]) async {
    for (var i = 0; i < n; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Widget _framed() => MediaQuery(
    data: MediaQueryData(
      size: phone,
      padding: const EdgeInsets.only(top: 47, bottom: 34),
      viewPadding: const EdgeInsets.only(top: 47, bottom: 34),
      platformBrightness: dark ? Brightness.dark : Brightness.light,
      disableAnimations: false,
    ),
    child: _child!,
  );

  void setSize(Size s) {
    size = s;
    t.view
      ..physicalSize = s
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 47, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 47, bottom: 34);
  }

  Future<void> open(
    FakeUnimiDataSource source, {
    FakeTimetableStore? timetable,
    FakeCredentialStore? credentials,
    FakeDeviceUnlocker? unlocker,
    FakeAppLockStore? lock,
    FakeExamAlertsStore? alerts,
    Set<int> favorites = const {5},
    bool settle = true,
    Widget? raw,
  }) async {
    setSize(phone);
    t.platformDispatcher.platformBrightnessTestValue = dark
        ? Brightness.dark
        : Brightness.light;
    final tt =
        timetable ?? (FakeTimetableStore()..selections['000123A'] = selection);
    _child =
        raw ??
        app(
          source,
          timetable: tt,
          credentials: credentials,
          unlocker: unlocker,
          lock: lock,
          alerts: alerts,
          favorites: FakeFavoriteLibrariesStore(favorites),
          theme: FakeThemeModeStore(dark ? ThemeMode.dark : ThemeMode.light),
        );
    await t.pumpWidget(_framed());
    if (settle) await pumpAll();
  }

  Finder _hit(Finder f) => f.hitTestable();
  Future<void> tap(Object what, {bool last = false, int at = 0}) async {
    final f = what is Finder ? what : find.text(what as String);
    if (_hit(f).evaluate().isEmpty) {
      await t.ensureVisible(f.first);
      await pumpAll(10);
    }
    final h = _hit(f);
    await t.tap(last ? h.last : h.at(at), warnIfMissed: false);
    await pumpAll(15);
  }

  Future<void> label(String l) => tap(find.bySemanticsLabel(RegExp(l)));
  Future<void> tab(String l) => tap(
    find.descendant(of: find.byType(SectionTabs), matching: find.text(l)),
  );
  Future<void> nav(String l) => tap(l, last: true);

  /// As tall as the content of the page on top.
  Future<void> tall() async {
    double h = 844;
    final pages = find.byType(BandPage).hitTestable();
    if (pages.evaluate().isNotEmpty) {
      final page = t.widget<BandPage>(pages.last);
      final child = find.byWidget(page.child).last;
      final view = find
          .descendant(of: pages.last, matching: find.byType(Viewport))
          .last;
      final below = 844 - t.getBottomLeft(view).dy;
      h = t.getTopLeft(child).dy + t.getSize(child).height + below;
    } else {
      final views = find.byType(Scrollable).hitTestable();
      for (final e in views.evaluate()) {
        final s = t.state<ScrollableState>(find.byWidget(e.widget));
        if (s.position.axis == Axis.vertical &&
            s.position.hasContentDimensions) {
          h = math.max(h, 844 + s.position.maxScrollExtent);
        }
      }
    }
    setSize(Size(390, math.max(844, h.ceilToDouble())));
    await pumpAll(10);
  }

  Future<void> scroll(double by) async {
    final v = find.byType(CustomScrollView).hitTestable();
    await t.drag(v.last, Offset(0, -by), warnIfMissed: false);
    await pumpAll(15);
  }

  Future<void> shot(String id, {bool isTall = true}) async {
    if (isTall) await tall();
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await pumpAll(2);
    final name = '$id.${dark ? 'dark' : 'light'}';
    await t.runAsync(
      () => capture(
        t.element(find.byType(View).first),
        t.binding.renderViews.first,
        name,
      ),
    );
    if (isTall) {
      setSize(phone);
      await pumpAll(5);
    }
  }
}

final only = Platform.environment['ONLY'];

void scene(String name, Future<void> Function(S s) run) {
  if (only != null && !RegExp(only!).hasMatch(name)) return;
  for (final dark in [false, true]) {
    testWidgets('$name ${dark ? 'scuro' : 'chiaro'}', (t) async {
      await t.runAsync(loadFonts);
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final s = S(t, dark);
      // A drawn overflow or a missing plugin mustn't stop the export.
      await run(s);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    });
  }
}

FakeCredentialStore remembered() => FakeCredentialStore((
  username: FakeUnimiDataSource.validUsername,
  password: FakeUnimiDataSource.validPassword,
));
FakeDeviceUnlocker faceId({bool ok = true}) =>
    FakeDeviceUnlocker(UnlockMethod.faceId)..recognises = ok;
