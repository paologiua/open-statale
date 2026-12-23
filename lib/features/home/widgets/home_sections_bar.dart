import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

/// The pages of Home as a row of icons: today, which is this page, exam
/// sessions, results, notices and labs.
class HomeSectionsBar extends StatelessWidget {
  const HomeSectionsBar({super.key, required this.notices});

  /// How many notices there are.
  final int notices;

  @override
  Widget build(BuildContext context) {
    void open(String route) => Navigator.of(context).pushNamed(route);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
          0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Section(icon: AppIcons.timetable, label: 'Oggi'),
            _Section(
              icon: AppIcons.examSessions,
              label: 'Appelli',
              onPress: () => open('/plan-exams'),
            ),
            _Section(
              icon: AppIcons.exam,
              label: 'Esiti',
              onPress: () => open('/exam-results'),
            ),
            _Section(
              icon: AppIcons.notice,
              label: 'Avvisi',
              count: notices,
              onPress: () => open('/notices'),
            ),
            _Section(
              icon: AppIcons.event,
              label: 'Laboratori',
              onPress: () => open('/events'),
            ),
          ],
        ),
      ),
    );
  }
}

/// One entry of the bar. Without [onPress] it is the current page.
class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.label,
    this.count = 0,
    this.onPress,
  });

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final current = onPress == null;
    final color = current ? colors.foreground : colors.mutedForeground;
    final content = Container(
      constraints: const BoxConstraints(minHeight: 60),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            width: 2,
            color: current ? colors.foreground : const Color(0x00000000),
          ),
        ),
      ),
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AppIcon(icon, size: 26, color: color),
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
            child: AppText(label, variant: AppTextVariant.label, color: color),
          ),
        ],
      ),
    );
    return Expanded(
      child: current
          ? Semantics(selected: true, child: content)
          : AppPressable(onPress: onPress, child: content),
    );
  }
}
