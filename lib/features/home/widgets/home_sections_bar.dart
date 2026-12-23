import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

/// The sections of Home.
enum HomeSection {
  today('Oggi', AppIcons.timetable),
  sessions('Appelli', AppIcons.examSessions),
  results('Esiti', AppIcons.exam),
  notices('Avvisi', AppIcons.notice),
  events('Laboratori', AppIcons.event);

  const HomeSection(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The tabs of Home, one for each [HomeSection].
class HomeSectionsBar extends StatelessWidget {
  const HomeSectionsBar({
    super.key,
    required this.current,
    required this.onChange,
    required this.notices,
  });

  final HomeSection current;
  final ValueChanged<HomeSection> onChange;

  /// How many notices there are.
  final int notices;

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
          for (final section in HomeSection.values)
            _Tab(
              section: section,
              current: section == current,
              count: section == HomeSection.notices ? notices : 0,
              onPress: () => onChange(section),
            ),
        ],
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.section,
    required this.current,
    required this.count,
    required this.onPress,
  });

  final HomeSection section;
  final bool current;
  final int count;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = current ? colors.foreground : colors.mutedForeground;
    final content = Container(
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
              AppIcon(section.icon, size: 26, color: color),
              if (count > 0)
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
                      '$count',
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
              section.label,
              variant: AppTextVariant.label,
              color: color,
            ),
          ),
        ],
      ),
    );
    return Expanded(
      child: Semantics(
        selected: current,
        child: AppPressable(onPress: onPress, child: content),
      ),
    );
  }
}
