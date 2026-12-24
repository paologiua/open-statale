import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/fees.dart';

/// What the student should know first: the exam results, then the fees. One
/// card per kind, each with a shape of its own. One alone fills the row; with
/// two, the second peeks in.
class TodoCards extends StatelessWidget {
  const TodoCards({
    super.key,
    required this.results,
    required this.fees,
    required this.now,
    required this.onOpenResults,
  });

  /// From [resultsToShow].
  final List<HomeResult> results;
  final Fees fees;
  final DateTime now;
  final VoidCallback onOpenResults;

  static bool isNeeded(List<HomeResult> results, Fees fees) =>
      results.isNotEmpty || fees.toPay > 0;

  @override
  Widget build(BuildContext context) {
    final cards = [
      if (results.isNotEmpty)
        ResultsCard(results: results, now: now, onPress: onOpenResults),
      if (fees.toPay > 0) FeesDueCard(fees: fees),
    ];
    final room = MediaQuery.sizeOf(context).width - AppSpacing.page * 2;
    final width = cards.length == 1 ? room : math.min(room * 0.85, 320.0);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, card) in cards.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.md),
              SizedBox(width: width, child: card),
            ],
          ],
        ),
      ),
    );
  }
}

/// The first of the [results] on a sheet: violet when it is to accept, peach
/// with an arrow to try again when the exam was not passed. The others are the
/// sheet below it. [onPress] opens them all.
class ResultsCard extends StatelessWidget {
  const ResultsCard({
    super.key,
    required this.results,
    required this.now,
    required this.onPress,
  });

  final List<HomeResult> results;
  final DateTime now;
  final VoidCallback onPress;

  static AppTint _tint(AppColors colors, HomeResult result) => result.pending
      ? colors.violet
      : result.failed
      ? colors.peach
      : colors.sky;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final first = results.first;
    final figure = first.failed ? '' : first.grade;
    return SheetCard(
      label: resultsLabel(results),
      title: first.course.isEmpty ? 'Vedi quali sono' : first.course,
      line: resultsLine(results, now: now),
      tint: _tint(colors, first),
      behind: results.length > 1 ? _tint(colors, results[1]) : null,
      figure: figure.isEmpty ? null : figure,
      icon: figure.isNotEmpty
          ? null
          : first.failed
          ? AppIcons.retake
          : AppIcons.results,
      onPress: onPress,
    );
  }
}

/// Fees to pay, and by when if the office says it, as a ticket. Opens the
/// fees in the profile.
class FeesDueCard extends StatelessWidget {
  const FeesDueCard({super.key, required this.fees});

  final Fees fees;

  @override
  Widget build(BuildContext context) => StubCard(
    label: 'Tasse da pagare',
    figure: formatEuro(fees.toPay),
    line: fees.nextDeadline.isEmpty ? '' : 'Scadenza ${fees.nextDeadline}',
    icon: AppIcons.fees,
    tint: context.colors.sun,
    onPress: () => Navigator.of(context).pushNamed('/fees'),
  );
}
