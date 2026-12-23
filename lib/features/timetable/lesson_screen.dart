import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/services/calendar_adder.dart';
import 'package:open_statale/services/link_opener.dart';

/// A lesson with everything the timetable portal tells about it, and what
/// can be done with it. Opened with the [Lesson] as route argument.
class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = ModalRoute.of(context)!.settings.arguments! as Lesson;
    final colors = context.colors;
    final links = ref.read(linkOpenerProvider);
    final over = lesson.end.isBefore(DateTime.now());
    final emails = lesson.teacherEmails;
    final facts = [
      if (lesson.site.isNotEmpty || lesson.siteAddress.isNotEmpty)
        InfoEntry(
          lesson.siteAddress.isEmpty || lesson.site.isEmpty
              ? 'Sede'
              : lesson.siteAddress,
          lesson.site.isEmpty ? lesson.siteAddress : lesson.site,
          icon: AppIcons.place,
        ),
      if (lesson.teacher.isNotEmpty)
        InfoEntry(
          emails.isEmpty ? 'Docente' : emails.join(', '),
          lesson.teacher,
          icon: AppIcons.teacher,
        ),
      if (lesson.path.isNotEmpty)
        InfoEntry('Percorso', lesson.path, icon: AppIcons.school),
      if (lesson.courseCode.isNotEmpty)
        InfoEntry(
          'Codice insegnamento',
          lesson.courseCode,
          icon: AppIcons.badge,
        ),
    ];
    final actions = [
      if (!over && !lesson.cancelled)
        QuickAction(
          label: 'Calendario',
          icon: AppIcons.addToCalendar,
          tint: colors.mint,
          onPress: () => _addToCalendar(ref, lesson),
        ),
      if (lesson.mapQuery.isNotEmpty)
        QuickAction(
          label: 'Mappa',
          icon: AppIcons.place,
          tint: colors.peach,
          onPress: () => links.openMap(lesson.mapQuery),
        ),
      if (emails.length == 1)
        QuickAction(
          label: 'Scrivi al docente',
          icon: AppIcons.mail,
          tint: colors.sky,
          onPress: () => links.open(mailUrl(emails.single, lesson)),
        ),
    ];

    final sections = <Widget>[
      if (lesson.cancelled)
        AppCard(
          tint: colors.sun,
          child: AppText(
            'Questa lezione è stata annullata.',
            variant: AppTextVariant.bodyStrong,
            color: colors.sun.foreground,
          ),
        ),
      FactPair(
        Fact(
          label: 'Inizio',
          value: formatTime(lesson.start),
          note: 'Fine ${formatTime(lesson.end)}',
          tint: colors.violet,
        ),
        lesson.room.isEmpty
            ? Fact(
                label: 'Durata',
                value: formatDuration(lesson.end.difference(lesson.start)),
                tint: lesson.cancelled ? colors.peach : colors.sun,
              )
            : Fact(
                label: 'Aula',
                value: roomName(lesson.room),
                note: lesson.roomCapacity > 0
                    ? '${lesson.roomCapacity} posti'
                    : '',
                tint: lesson.cancelled ? colors.peach : colors.sun,
              ),
      ),
      if (lesson.onlineLinks.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, link) in lesson.onlineLinks.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Segui online',
                icon: AppIcons.online,
                variant: i == 0
                    ? AppButtonVariant.primary
                    : AppButtonVariant.outline,
                onPress: () => links.open(link),
              ),
            ],
          ],
        ),
      if (actions.isNotEmpty) QuickActions(actions: actions),
      if (lesson.notes.isNotEmpty)
        AppCard(
          tint: colors.mint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppIcon(AppIcons.note, color: colors.mint.foreground),
                  const SizedBox(width: AppSpacing.sm),
                  const AppText('Note', variant: AppTextVariant.bodyStrong),
                ],
              ),
              for (final note in lesson.notes) ...[
                const SizedBox(height: AppSpacing.xs),
                AppText(note),
              ],
            ],
          ),
        ),
      if (facts.isNotEmpty) InfoTileGroup(label: 'Dettagli', entries: facts),
      // One mail for each: a single action wouldn't say to whom.
      if (emails.length > 1)
        AppTileGroup(
          label: 'Scrivi ai docenti',
          children: [
            for (final email in emails)
              AppTile(
                leading: AppIcon(AppIcons.mail, color: colors.primaryText),
                title: email,
                onPress: () => links.open(mailUrl(email, lesson)),
              ),
          ],
        ),
      AppTileGroup(
        children: [
          AppTile(
            leading: AppIcon(AppIcons.courseInfo, color: colors.primaryText),
            title: 'Informazioni sul corso',
            subtitle: 'Programma, docenti, MyAriel e gruppo Telegram',
            onPress: () => Navigator.of(context).pushNamed(
              '/course-info',
              arguments: CourseRef(
                name: lesson.courseName,
                timetableCode: lesson.courseCode,
                teacher: lesson.teacher,
              ),
            ),
          ),
        ],
      ),
    ];

    return AppScaffold(
      body: BandDetailPage(
        color: colors.artPeach,
        context: [
          formatLongDay(lesson.start),
          if (lesson.type.isNotEmpty) lesson.type,
        ].join(' · '),
        title: courseTitle(lesson.courseName),
        children: [
          for (final (i, section) in sections.indexed)
            Appear(index: i, child: section),
        ],
      ),
    );
  }

  Future<void> _addToCalendar(WidgetRef ref, Lesson lesson) => ref
      .read(calendarAdderProvider)
      .add(
        title: courseTitle(lesson.courseName),
        start: lesson.start,
        end: lesson.end,
        location: [
          lessonPlace(lesson),
          if (lesson.siteAddress.isNotEmpty) lesson.siteAddress,
        ].where((p) => p.isNotEmpty).join(', '),
        notes: [
          if (lesson.type.isNotEmpty) lesson.type,
          if (lesson.teacher.isNotEmpty) lesson.teacher,
          ...lesson.notes,
        ].join('\n'),
      );
}

/// A new email to [email] about the course of [lesson].
String mailUrl(String email, Lesson lesson) => Uri(
  scheme: 'mailto',
  path: email,
  query: 'subject=${Uri.encodeComponent(courseTitle(lesson.courseName))}',
).toString();
