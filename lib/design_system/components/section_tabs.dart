import 'package:flutter/widgets.dart';

import '../primitives/app_icon.dart';
import '../primitives/app_pressable.dart';
import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';

/// One tab of [SectionTabs].
class SectionTab {
  const SectionTab({required this.label, required this.icon, this.count = 0});

  final String label;
  final IconData icon;

  /// Shown on the icon when it isn't 0.
  final int count;
}

/// A row of icons that switches between the sections of a page. See
/// [SectionedPage].
class SectionTabs extends StatelessWidget {
  const SectionTabs({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChange,
  });

  final List<SectionTab> tabs;
  final int index;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.border)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, tab) in tabs.indexed)
            Expanded(
              child: Semantics(
                selected: i == index,
                child: AppPressable(
                  onPress: () => onChange(i),
                  child: _Tab(tab: tab, current: i == index),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({required this.tab, required this.current});

  final SectionTab tab;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = current ? colors.foreground : colors.mutedForeground;
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            width: 2,
            color: current ? colors.foreground : const Color(0x00000000),
          ),
        ),
      ),
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.md),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AppIcon(tab.icon, size: 26, color: color),
              if (tab.count > 0)
                Positioned(
                  left: 14,
                  top: -8,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: AppRadii.pillAll,
                    ),
                    child: AppText(
                      '${tab.count}',
                      variant: AppTextVariant.label,
                      color: colors.onPrimary,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: AppText(
              tab.label,
              variant: AppTextVariant.label,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
