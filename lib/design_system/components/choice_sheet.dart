import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import 'app_sheet.dart';

/// A few options, one of which is the current one.
class AppChoice {
  const AppChoice({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<String> options;

  /// Its place in [options].
  final int selected;
  final ValueChanged<int> onSelect;

  String get current => options[selected];
}

/// Lets one pick an option of [choice] in a panel that rises from the bottom.
/// [title] says what is chosen.
Future<void> showAppChoice(
  BuildContext context, {
  required String title,
  required AppChoice choice,
}) async {
  final picked = await showAppSheet<int>(
    context,
    title: title,
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final i in Iterable<int>.generate(choice.options.length))
          _Option(choice: choice, index: i),
      ],
    ),
  );
  if (picked != null && picked != choice.selected) choice.onSelect(picked);
}

/// One of the options, with the same lines as `DetailRows`.
class _Option extends StatelessWidget {
  const _Option({required this.choice, required this.index});

  final AppChoice choice;
  final int index;

  @override
  Widget build(BuildContext context) {
    final selected = index == choice.selected;
    return Semantics(
      selected: selected,
      child: AppPressable(
        onPress: () => Navigator.of(context).pop(index),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            border: index == choice.options.length - 1
                ? null
                : Border(bottom: BorderSide(color: context.colors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  choice.options[index],
                  variant: selected
                      ? AppTextVariant.bodyStrong
                      : AppTextVariant.body,
                ),
              ),
              if (selected)
                AppIcon(
                  AppIcons.check,
                  size: 18,
                  color: context.colors.primaryText,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
