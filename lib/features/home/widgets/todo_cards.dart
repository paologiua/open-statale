import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/fees.dart';

/// What the student should do first, as a card: the exam results or the fees,
/// as [feesFirst] says. The other is a row below it.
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

  /// Also when the portal doesn't show the fees, or it would seem that all is
  /// paid.
  static bool isNeeded(List<HomeResult> results, Fees fees) =>
      results.isNotEmpty || fees.toPay > 0 || !fees.available;

  @override
  Widget build(BuildContext context) {
    void openFees() => Navigator.of(context).pushNamed('/fees');
    final hasFees = fees.toPay > 0 || !fees.available;
    final feesOnTop = feesFirst(results, fees, now: now);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (feesOnTop)
            FeesCard(fees: fees, onPress: openFees)
          else
            ResultsCard(results: results, now: now, onPress: onOpenResults),
          if (feesOnTop ? results.isNotEmpty : hasFees) ...[
            const SizedBox(height: AppSpacing.md),
            if (feesOnTop)
              _ResultsRow(results: results, onPress: onOpenResults)
            else
              _FeesRow(fees: fees, onPress: openFees),
          ],
        ],
      ),
    );
  }
}

/// The colour that says what a result is.
AppTint _tint(AppColors colors, HomeResult result) => result.pending
    ? colors.violet
    : result.failed
    ? colors.peach
    : colors.sky;

class _ResultsRow extends StatelessWidget {
  const _ResultsRow({required this.results, required this.onPress});

  final List<HomeResult> results;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MoreRow(
      mini: MiniSheet(
        tint: _tint(colors, results.first),
        behind: results.length > 1 ? _tint(colors, results[1]) : null,
      ),
      title: resultsLabel(results),
      lines: resultsLines(results),
      onPress: onPress,
    );
  }
}

class _FeesRow extends StatelessWidget {
  const _FeesRow({required this.fees, required this.onPress});

  final Fees fees;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => MoreRow(
    mini: const MiniTicket(),
    title: fees.available ? 'Tasse da pagare' : 'Tasse non disponibili',
    lines: [
      (
        text: !fees.available
            ? 'Il portale non le mostra ora'
            : [
                formatEuro(fees.toPay),
                if (fees.nextDeadline.isNotEmpty)
                  'scadenza ${fees.nextDeadline}',
              ].join(', '),
        end: '',
      ),
    ],
    onPress: onPress,
  );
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final first = results.first;
    final figure = first.failed ? '' : first.grade;
    return SheetCard(
      label: resultsLabel(results),
      title: first.course,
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

/// Fees to pay, and by when if the office says it, as a ticket. A torn one when
/// the portal doesn't show them.
class FeesCard extends StatelessWidget {
  const FeesCard({super.key, required this.fees, required this.onPress});

  final Fees fees;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => fees.available
      ? StubCard(
          label: 'Tasse da pagare',
          figure: formatEuro(fees.toPay),
          line: fees.nextDeadline.isEmpty
              ? ''
              : 'Scadenza ${fees.nextDeadline}',
          icon: AppIcons.fees,
          tint: context.colors.sun,
          onPress: onPress,
        )
      : StubCard.torn(
          label: 'Tasse',
          title: 'Non disponibili',
          line: 'Il portale non le mostra ora',
          icon: AppIcons.fees,
          tint: context.colors.sun,
          onPress: onPress,
        );
}
