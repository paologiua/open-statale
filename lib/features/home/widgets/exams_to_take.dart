import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/home/home_format.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/exam_cards.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/exam_session.dart';

/// The exams open to registration, or the next sessions when none is. A card
/// opens the sessions of its exam.
class ExamsToTake extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final surfaces = [colors.artLilac, colors.artPeach, colors.artMint];
    return ExamCards(
      title: open ? 'Iscrizioni aperte' : 'Prossimi appelli',
      onOpen: onOpen,
      cards: [
        for (final (i, (:exam, :session)) in exams.indexed)
          (
            course: courseTitle(exam.name),
            countdown: daysUntil(session.day!, today: now),
            lines: [
              formatLongDay(session.day!, now: now),
              // The day comes from another page, later or not at all.
              if (_details(ref, exam, session) case final details)
                open
                    ? closingLine(details?.closesDay, now: now)
                    : openingLine(details?.opensDay, now: now),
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

  /// [session] with its registration window, null until it is known.
  ExamSession? _details(WidgetRef ref, PlanExam exam, ExamSession session) =>
      ref
          .watch(examSessionsProvider(exam.code))
          .value
          ?.where(
            (s) =>
                s.canRegister == session.canRegister && s.date == session.date,
          )
          .firstOrNull;
}
