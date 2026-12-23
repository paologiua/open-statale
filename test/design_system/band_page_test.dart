import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/design_system/design_system.dart';

const _content = Key('content');
const _short = SizedBox(key: _content, height: 40, width: 40);

Widget _host(Widget page, {required bool still}) => MaterialApp(
  theme: AppTheme.materialLight,
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(390, 844),
      padding: const EdgeInsets.only(top: 47),
      disableAnimations: still,
    ),
    child: FTheme(
      data: AppTheme.forLight,
      child: AppScaffold(body: page),
    ),
  ),
);

void main() {
  for (final still in [false, true]) {
    final motion = still ? 'reduced motion' : 'motion';

    testWidgets('a short detail rises to the top, $motion', (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          const BandDetailPage(
            color: Color(0xFFCFE3FF),
            title: 'Sala Studio',
            context: 'Biblioteca',
            children: [_short],
          ),
          still: still,
        ),
      );
      final before = tester.getTopLeft(find.byKey(_content)).dy;
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();

      final top = tester.getTopLeft(find.byKey(_content)).dy;
      expect(before, greaterThan(top));
      expect(top, moreOrLessEquals(47 + BandBar.height + AppSpacing.xl));
    });

    testWidgets('a short section rises to the top, $motion', (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          SectionedPage(
            band: const IllustratedHero(
              title: 'Lezioni',
              message: 'Oggi',
              drawing: AppDrawing.strolling,
            ),
            tabs: const [
              SectionTab(label: 'Giorno', icon: AppIcons.timetable),
              SectionTab(label: 'Corsi', icon: AppIcons.curriculum),
            ],
            index: 0,
            onChange: (_) {},
            onRefresh: () async {},
            child: _short,
          ),
          still: still,
        ),
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();

      final tabs = tester.getRect(find.byType(SectionTabs));
      expect(tabs.top, moreOrLessEquals(47));
      expect(
        tester.getTopLeft(find.byKey(_content)).dy,
        moreOrLessEquals(tabs.bottom),
      );
    });
  }

  testWidgets('the words scroll away and the bar takes the title', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        SectionedPage(
          bar: const BandBar(title: 'Profilo', scrolledTitle: 'Marta Rinaldi'),
          band: const IllustratedHero(
            title: 'Marta Rinaldi',
            message: 'Informatica',
            drawing: AppDrawing.groovy,
            low: true,
          ),
          tabs: const [
            SectionTab(label: 'Dati', icon: AppIcons.timetable),
            SectionTab(label: 'Tasse', icon: AppIcons.fees),
          ],
          index: 0,
          onChange: (_) {},
          onRefresh: () async {},
          child: _short,
        ),
        still: false,
      ),
    );
    final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
    double words() => tester.getTopLeft(find.text('Informatica')).dy;
    final start = words();
    expect(find.text('Profilo'), findsOneWidget);
    expect(find.text('Marta Rinaldi'), findsOneWidget);

    page.position.jumpTo(60);
    await tester.pumpAndSettle();
    expect(words(), moreOrLessEquals(start - 60));
    expect(find.text('Profilo'), findsOneWidget);

    page.position.jumpTo(page.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Profilo'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(PinnedHeaderSliver).first,
        matching: find.text('Marta Rinaldi'),
      ),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.byType(SectionTabs)).dy,
      moreOrLessEquals(47 + BandBar.height),
    );
  });

  for (final still in [false, true]) {
    testWidgets('a subject scrolls like the other pages, '
        '${still ? 'reduced motion' : 'motion'}', (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          SubjectPage(
            barTitle: 'Corso',
            title: 'Basi di dati',
            tint: AppColors.light.sun,
            icon: SubjectIcons.databases,
            years: AppChoice(
              options: const ['2026/27', '2025/26'],
              selected: 0,
              onSelect: (_) {},
            ),
            tabs: const [
              SectionTab(label: 'Panoramica', icon: AppIcons.services),
              SectionTab(label: 'Programma', icon: AppIcons.exam),
            ],
            onTab: (_) {},
            child: _short,
          ),
          still: still,
        ),
      );
      final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
      double words() => tester.getTopLeft(find.text('Anno 2026/27')).dy;
      double tabs() => tester.getTopLeft(find.byType(SectionTabs)).dy;
      final start = words();
      final tabsStart = tabs();

      page.position.jumpTo(24);
      await tester.pumpAndSettle();
      expect(words(), moreOrLessEquals(start - 24));
      expect(tabs(), moreOrLessEquals(tabsStart - 24));
      expect(find.text('Corso'), findsOneWidget);

      page.position.jumpTo(page.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.text('Corso'), findsNothing);
      expect(find.text('2026/27'), findsOneWidget);
      expect(tabs(), moreOrLessEquals(47 + BandBar.height));
    });
  }
}
