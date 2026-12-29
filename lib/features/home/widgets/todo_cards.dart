import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/fees.dart';

/// What the student should do first, as a card: the exam results, else what ends
/// first of the registrations that opened, one for each exam, and the fees.
/// The others are a row below it, which shows their cards in a panel, or opens
/// the only one.
class TodoCards extends StatelessWidget {
  const TodoCards({
    super.key,
    required this.results,
    required this.opened,
    required this.fees,
    required this.now,
    required this.onOpenResults,
  });

  /// From [resultsToShow].
  final List<HomeResult> results;

  /// From [openAlerts].
  final List<OpenExam> opened;
  final Fees fees;
  final DateTime now;
  final VoidCallback onOpenResults;

  static bool isNeeded(
    List<HomeResult> results,
    List<OpenExam> opened,
    Fees fees,
  ) => results.isNotEmpty || opened.isNotEmpty || fees.toPay > 0;

  @override
  Widget build(BuildContext context) {
    final todos = <_Todo>[
      for (final exam in opened)
        _Todo(
          opened: exam,
          open: () => Navigator.of(context).pushNamed(
            '/exam-sessions',
            arguments: ExamSessionsArgs(
              exam.exam,
              look: CourseLook.row(context, exam.exam.name, exam.exam.code),
            ),
          ),
          card: (onPress) =>
              OpenedCard(opened: exam, now: now, onPress: onPress),
        ),
    ];
    if (fees.toPay > 0) {
      todos.insert(
        feesPlace(opened, parseExamDate(fees.nextDeadline)),
        _Todo(
          open: () => Navigator.of(context).pushNamed('/fees'),
          card: (onPress) => FeesDueCard(fees: fees, onPress: onPress),
        ),
      );
    }
    final others = results.isEmpty ? todos.skip(1).toList() : todos;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (results.isNotEmpty)
            ResultsCard(results: results, now: now, onPress: onOpenResults)
          else
            todos.first.card(todos.first.open),
          if (others.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            MoreRow(
              cards: othersInMiniature([
                for (final t in others) ?t.opened,
              ], fees: others.any((t) => t.opened == null)),
              title: others.length == 1
                  ? "Un'altra cosa da fare"
                  : 'Altre ${others.length} cose da fare',
              line: otherTodosLine([
                for (final t in others) ?t.opened,
              ], fees: others.any((t) => t.opened == null)),
              onPress: others.length == 1
                  ? others.single.open
                  : () => _showAll(context, others),
            ),
          ],
        ],
      ),
    );
  }

  static Future<void> _showAll(BuildContext context, List<_Todo> todos) async {
    final picked = await showAppSheet<_Todo>(
      context,
      title: 'Altre cose da fare',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final todo in todos) ...[
            const SizedBox(height: AppSpacing.md),
            todo.card(() => Navigator.of(context).pop(todo)),
          ],
        ],
      ),
    );
    if (context.mounted) picked?.open();
  }
}

/// The cards beside the row of the others: the fees in front, then the
/// registrations. From three on, the third is the sheet of the results: the
/// fan stands for the cards of Home, it doesn't count them.
List<MiniCard> othersInMiniature(List<OpenExam> opened, {required bool fees}) {
  final cards = [
    if (fees) MiniCard.ticket,
    for (final _ in opened) MiniCard.plain,
  ];
  return cards.length < 3 ? cards : [...cards.take(2), MiniCard.sheet];
}

/// A thing to do and its card.
class _Todo {
  const _Todo({required this.open, required this.card, this.opened});

  /// Null for the fees.
  final OpenExam? opened;
  final VoidCallback open;
  final Widget Function(VoidCallback onPress) card;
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

/// An exam whose registrations opened, as the student asked to be told, with a
/// large bell. With more sessions open another card shows below it.
class OpenedCard extends StatelessWidget {
  const OpenedCard({
    super.key,
    required this.opened,
    required this.now,
    required this.onPress,
  });

  final OpenExam opened;
  final DateTime now;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => BellCard(
    label: openAlertsLabel(opened),
    title: courseTitle(opened.exam.name),
    line: openAlertsLine(opened, now: now),
    tint: context.colors.mint,
    stacked: opened.sessions.length > 1,
    onPress: onPress,
  );
}

/// That the portal doesn't show the fees, or it would seem that all is paid. A
/// row like the one of the other things to do, which it goes below.
class FeesUnavailableRow extends StatelessWidget {
  const FeesUnavailableRow({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
    child: MoreRow(
      cards: const [MiniCard.ticket],
      title: 'Tasse non disponibili',
      line: 'Il portale non le mostra ora',
      onPress: () => Navigator.of(context).pushNamed('/fees'),
    ),
  );
}

/// Fees to pay, and by when if the office says it, as a ticket.
class FeesDueCard extends StatelessWidget {
  const FeesDueCard({super.key, required this.fees, required this.onPress});

  final Fees fees;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => StubCard(
    label: 'Tasse da pagare',
    figure: formatEuro(fees.toPay),
    line: fees.nextDeadline.isEmpty ? '' : 'Scadenza ${fees.nextDeadline}',
    icon: AppIcons.fees,
    tint: context.colors.sun,
    onPress: onPress,
  );
}
