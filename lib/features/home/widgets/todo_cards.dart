import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/models/student_status.dart';

/// Exam results that wait to be accepted or rejected. [onPress] opens the
/// results.
class PendingResultsCard extends StatelessWidget {
  const PendingResultsCard({
    super.key,
    required this.status,
    required this.onPress,
  });

  final StudentStatus status;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final results = status.pendingResults.map(pendingResultParts).toList();
    final only = results.length == 1 ? results.single : null;
    return _TodoCard(
      leading: only != null && only.grade.isNotEmpty
          ? ValueTile(only.grade)
          : const ValueTile.icon(AppIcons.exam),
      title: switch (results.length) {
        0 => 'Hai esiti da accettare',
        1 => 'Hai un esito da accettare',
        final n => 'Hai $n esiti da accettare',
      },
      lines: [
        if (only != null)
          only.course
        else
          for (final r in results)
            r.grade.isEmpty ? r.course : '${r.course} · ${r.grade}',
        'Entro 10 giorni dalla pubblicazione, su unimia.',
      ],
      onPress: onPress,
    );
  }
}

/// Fees to pay, and by when if the office says it. Opens the fees.
class FeesDueCard extends StatelessWidget {
  const FeesDueCard({super.key, required this.fees, this.onPress});

  final Fees fees;

  /// Defaults to opening the fees in the profile.
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) => _TodoCard(
    leading: ValueTile.icon(AppIcons.fees, tint: context.colors.sun),
    title: 'Tasse da pagare: ${formatEuro(fees.toPay)}',
    lines: [if (fees.nextDeadline.isNotEmpty) 'Scadenza ${fees.nextDeadline}'],
    onPress: onPress ?? () => Navigator.of(context).pushNamed('/fees'),
  );
}

/// All the fees are paid. [onPress] opens the payments.
class FeesPaidCard extends StatelessWidget {
  const FeesPaidCard({super.key, required this.onPress});

  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => _TodoCard(
    leading: ValueTile.icon(AppIcons.fees, tint: context.colors.mint),
    title: 'Tasse in regola',
    lines: const ['Vedi i pagamenti'],
    onPress: onPress,
  );
}

class _TodoCard extends StatelessWidget {
  const _TodoCard({
    required this.leading,
    required this.title,
    required this.lines,
    required this.onPress,
  });

  final Widget leading;
  final String title;
  final List<String> lines;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => AppCard.raised(
    onPress: onPress,
    child: Row(
      children: [
        leading,
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(title, variant: AppTextVariant.bodyStrong),
              for (final line in lines)
                AppText(
                  line,
                  variant: AppTextVariant.bodySmall,
                  tone: AppTextTone.muted,
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const AppIcon(AppIcons.chevronRight, size: 20),
      ],
    ),
  );
}
