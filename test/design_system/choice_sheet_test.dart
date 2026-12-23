import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/design_system/design_system.dart';

void main() {
  const title = 'Anno accademico';
  late List<int> picked;

  Future<void> open(WidgetTester tester) async {
    picked = [];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.materialLight,
        builder: (_, child) => FTheme(data: AppTheme.forLight, child: child!),
        home: Builder(
          builder: (context) => Center(
            child: AppButton(
              label: 'Apri',
              onPress: () => showAppChoice(
                context,
                title: title,
                choice: AppChoice(
                  options: const ['2026/27', '2025/26', '2024/25'],
                  selected: 0,
                  onSelect: picked.add,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
    expect(find.text(title), findsOneWidget);
  }

  testWidgets('picks another option and marks the current one', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    expect(find.byIcon(AppIcons.check), findsOneWidget);
    expect(
      tester.getSemantics(find.text('2026/27')),
      isSemantics(label: '2026/27', isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('2025/26')),
      isSemantics(label: '2025/26', isButton: true, isSelected: false),
    );

    await tester.tap(find.text('2025/26'));
    await tester.pumpAndSettle();
    expect(find.text(title), findsNothing);
    expect(picked, [1]);
    semantics.dispose();
  });

  testWidgets('the current option, a tap outside or a drag only close it', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('2026/27'));
    await tester.pumpAndSettle();
    expect(find.text(title), findsNothing);

    await open(tester);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.text(title), findsNothing);

    await open(tester);
    await tester.fling(find.text('2025/26'), const Offset(0, 300), 1500);
    await tester.pumpAndSettle();
    expect(find.text(title), findsNothing);
    expect(picked, isEmpty);
  });
}
