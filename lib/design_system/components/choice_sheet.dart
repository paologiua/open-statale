import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../icons/app_icons.dart';
import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'section_header.dart';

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

/// Lets one pick an option of [choice] in a panel that rises from the bottom,
/// with the same shape as the panel of the pages. [title] says what is
/// chosen. A tap outside or a drag down closes it.
Future<void> showAppChoice(
  BuildContext context, {
  required String title,
  required AppChoice choice,
}) async {
  final picked = await showFSheet<int>(
    context: context,
    side: FLayout.btt,
    mainAxisMaxRatio: 0.8,
    barrierLabel: 'Chiudi',
    builder: (context) => _ChoiceSheet(title: title, choice: choice),
  );
  if (picked != null && picked != choice.selected) choice.onSelect(picked);
}

class _ChoiceSheet extends StatelessWidget {
  const _ChoiceSheet({required this.title, required this.choice});

  final String title;
  final AppChoice choice;

  @override
  Widget build(BuildContext context) => Semantics(
    scopesRoute: true,
    namesRoute: true,
    explicitChildNodes: true,
    label: title,
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.xl),
        ),
      ),
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: SectionHeader(title),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final i in Iterable<int>.generate(choice.options.length))
                    _option(context, i),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// With the same lines as `DetailRows`.
  Widget _option(BuildContext context, int i) {
    final selected = i == choice.selected;
    return Semantics(
      selected: selected,
      child: AppPressable(
        onPress: () => Navigator.of(context).pop(i),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            border: i == choice.options.length - 1
                ? null
                : Border(bottom: BorderSide(color: context.colors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  choice.options[i],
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
