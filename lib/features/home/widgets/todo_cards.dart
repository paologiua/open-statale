import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/models/student_status.dart';

/// What waits for the student: the results to accept, then the fees. Side by
/// side when there are both, unless the text is large.
class TodoCards extends StatelessWidget {
  const TodoCards({
    super.key,
    required this.status,
    required this.fees,
    required this.onOpenResults,
  });

  final StudentStatus status;
  final Fees fees;
  final VoidCallback onOpenResults;

  static bool isNeeded(StudentStatus status, Fees fees) =>
      status.hasPendingResults || fees.toPay > 0;

  @override
  Widget build(BuildContext context) {
    final both = status.hasPendingResults && fees.toPay > 0;
    final half = both && !context.largeText;
    final results = PendingResultsCard(
      status: status,
      half: half,
      onPress: onOpenResults,
    );
    final due = FeesDueCard(fees: fees, half: half);
    if (!both) return status.hasPendingResults ? results : due;
    if (half) {
      return BentoRow(
        tiles: [
          BentoTile(child: results),
          BentoTile(child: due),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        results,
        const SizedBox(height: AppSpacing.md),
        due,
      ],
    );
  }
}

/// Exam results that wait to be accepted or rejected: the grade of the only
/// one, or how many they are. [onPress] opens the results.
class PendingResultsCard extends StatelessWidget {
  const PendingResultsCard({
    super.key,
    required this.status,
    required this.onPress,
    this.half = false,
  });

  final StudentStatus status;
  final VoidCallback onPress;
  final bool half;

  @override
  Widget build(BuildContext context) {
    final results = status.pendingResults.map(pendingResultParts).toList();
    final only = results.length == 1 ? results.single : null;
    final grades = [
      for (final r in results)
        if (r.grade.isNotEmpty) r.grade,
    ];
    final card = half ? FigureCard.half : FigureCard.new;
    return card(
      label: only != null ? 'Esito da accettare' : 'Esiti da accettare',
      // The portal may not say which results they are.
      icon: results.isEmpty ? AppIcons.exam : null,
      figure: results.isEmpty
          ? null
          : only != null && only.grade.isNotEmpty
          ? only.grade
          : '${results.length}',
      lines: [
        if (only != null)
          only.course
        else if (grades.isNotEmpty)
          '${grades.length == 1 ? 'Voto' : 'Voti'} ${joinWords(grades)}',
        if (!half) 'Entro 10 giorni, su unimia',
      ],
      tint: context.colors.violet,
      onPress: onPress,
    );
  }
}

/// Fees to pay, and by when if the office says it. Opens the fees.
class FeesDueCard extends StatelessWidget {
  const FeesDueCard({
    super.key,
    required this.fees,
    this.onPress,
    this.half = false,
  });

  final Fees fees;

  /// Defaults to opening the fees in the profile.
  final VoidCallback? onPress;
  final bool half;

  @override
  Widget build(BuildContext context) {
    final card = half ? FigureCard.half : FigureCard.new;
    return card(
      label: 'Tasse da pagare',
      figure: formatEuro(fees.toPay),
      lines: [
        if (fees.nextDeadline.isNotEmpty) 'Scadenza ${fees.nextDeadline}',
      ],
      tint: context.colors.sun,
      onPress: onPress ?? () => Navigator.of(context).pushNamed('/fees'),
    );
  }
}

/// All the fees are paid. [onPress] opens the payments.
class FeesPaidCard extends StatelessWidget {
  const FeesPaidCard({super.key, required this.onPress});

  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => FigureCard(
    label: 'Tasse in regola',
    icon: AppIcons.fees,
    lines: const ['Vedi i pagamenti'],
    tint: context.colors.mint,
    onPress: onPress,
  );
}
