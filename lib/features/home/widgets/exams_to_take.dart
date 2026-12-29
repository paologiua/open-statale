import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/exam_cards.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';

/// The exams open to registration, or the next sessions when none is. A card
/// opens the sessions of its exam. Those open say until when, with a bell if
/// the student asked to be told.
class ExamsToTake extends StatelessWidget {
  const ExamsToTake({
    super.key,
    required this.exams,
    required this.open,
    required this.now,
    required this.onOpen,
  });

  /// Not empty.
  final List<ExamToTake> exams;

  /// Whether they are open to registration.
  final bool open;
  final DateTime now;

  /// Opens the list of all the exams.
  final VoidCallback onOpen;

  /// In turn: most sessions are far, so the time left would give them all
  /// the same one.
  static const _drawings = [
    AppDrawing.meditating,
    AppDrawing.groovy,
    AppDrawing.reading,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final surfaces = [colors.artLilac, colors.artPeach, colors.artMint];
    return ExamCards(
      title: open ? 'Iscrizioni aperte' : 'Prossimi appelli',
      onOpen: onOpen,
      cards: [
        for (final (i, (:exam, :session, :alerted)) in exams.indexed)
          (
            course: courseTitle(exam.name),
            badge: switch (session.closesDay) {
              final closes? when open => upperFirst(untilDay(closes, now: now)),
              _ => daysUntil(session.day!, today: now),
            },
            alerted: alerted,
            lines: open && session.closesDay != null
                ? [
                    '${formatLongDay(session.day!, now: now)}, '
                        '${lowerFirst(daysUntil(session.day!, today: now))}',
                  ]
                : [
                    formatLongDay(session.day!, now: now),
                    if (!open) openingLine(session.opensDay, now: now),
                  ],
            drawing: _drawings[i % _drawings.length],
            surface: surfaces[i % surfaces.length],
            onPress: () => Navigator.of(context).pushNamed(
              '/exam-sessions',
              arguments: ExamSessionsArgs(
                exam,
                look: CourseLook.row(context, exam.name, exam.code),
              ),
            ),
          ),
      ],
    );
  }
}
