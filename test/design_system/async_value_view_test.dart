import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/design_system/design_system.dart';

Widget host(AsyncValue<String> value, {VoidCallback? onRetry}) => MaterialApp(
  theme: AppTheme.materialLight,
  home: FTheme(
    data: AppTheme.forLight,
    child: AsyncValueView<String>(
      value: value,
      data: (_, v) => Text('data: $v'),
      loading: (_) => const Text('loading'),
      onRetry: onRetry ?? () {},
    ),
  ),
);

void main() {
  testWidgets('shows the data', (tester) async {
    await tester.pumpWidget(host(const AsyncData('ok')));
    expect(find.text('data: ok'), findsOneWidget);
  });

  testWidgets('shows the loading placeholder', (tester) async {
    await tester.pumpWidget(host(const AsyncLoading()));
    expect(find.text('loading'), findsOneWidget);
  });

  testWidgets('keeps the old data while refreshing', (tester) async {
    await tester.pumpWidget(
      host(
        // What a provider refreshing after 'old' holds.
        // ignore: invalid_use_of_internal_member
        const AsyncLoading<String>().copyWithPrevious(const AsyncData('old')),
      ),
    );
    expect(find.text('data: old'), findsOneWidget);
  });

  testWidgets('shows an error with a working retry button', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      host(
        const AsyncError<String>('boom', StackTrace.empty),
        onRetry: () => retried++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riprova'));
    await tester.pumpAndSettle();
    expect(retried, 1);
  });
}
