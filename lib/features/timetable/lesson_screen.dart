import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/external_mark.dart';
import 'package:open_statale/features/shared/open_link.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/services/calendar_adder.dart';
import 'package:open_statale/services/link_opener.dart';

/// A lesson with everything the timetable portal tells about it, and what
/// can be done with it. Opened with [LessonArgs] as route argument.
class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = ModalRoute.of(context)!.settings.arguments! as LessonArgs;
    final lesson = args.lesson;
    final look =
        args.look ??
        CourseLook.row(context, lesson.courseName, lesson.courseCode);
    final color = context.colors.primaryText;
    final over = lesson.end.isBefore(DateTime.now());
    final duration = formatDuration(lesson.end.difference(lesson.start));

    final details = [
      // Without a room it is already above.
      if (lesson.room.isNotEmpty) DetailRow('Durata', duration),
      if (lesson.path.isNotEmpty)
        DetailRow('Percorso', degreePath(lesson.path)),
      if (lesson.courseCode.isNotEmpty) DetailRow('Codice', lesson.courseCode),
    ];

    final blocks = <Widget>[
      if (lesson.cancelled)
        AppCard(
          tint: context.colors.sun,
          child: AppText(
            'Questa lezione è stata annullata.',
            variant: AppTextVariant.bodyStrong,
            color: context.colors.sun.foreground,
          ),
        ),
      FactPair(
        Fact(
          label: 'Inizio',
          value: formatTime(lesson.start),
          note: 'Fine ${formatTime(lesson.end)}',
        ),
        lesson.room.isEmpty
            ? Fact(label: 'Durata', value: duration)
            : Fact(
                label: 'Aula',
                value: roomName(lesson.room),
                note: lesson.roomCapacity > 0
                    ? '${lesson.roomCapacity} posti'
                    : '',
              ),
      ),
      if (lesson.notes.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader('Note'),
            for (final (i, note) in lesson.notes.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              AppText(sentenceCase(note)),
            ],
          ],
        ),
      AppTileGroup(
        children: [
          for (final link in lesson.onlineLinks)
            AppTile(
              leading: AppIcon(AppIcons.online, color: color),
              title: 'Segui online',
              subtitle: Uri.tryParse(link)?.host,
              trailing: const ExternalMark(),
              onPress: () => openLink(context, ref, link),
            ),
          AppTile(
            leading: AppIcon(AppIcons.courseInfo, color: color),
            title: 'Informazioni sul corso',
            subtitle: 'Programma, docenti, MyAriel e gruppo Telegram',
            onPress: () => Navigator.of(context).pushNamed(
              '/course-info',
              arguments: CourseInfoArgs(
                CourseRef(
                  name: lesson.courseName,
                  timetableCode: lesson.courseCode,
                  teacher: lesson.teacher,
                ),
                look: look,
              ),
            ),
          ),
          if (!over && !lesson.cancelled)
            AppTile(
              leading: AppIcon(AppIcons.addToCalendar, color: color),
              title: 'Aggiungi al calendario',
              showChevron: false,
              onPress: () => _addToCalendar(ref, lesson),
            ),
        ],
      ),
      if (lesson.mapQuery.isNotEmpty)
        AppTileGroup(
          label: 'Dove',
          children: [
            AppTile(
              leading: AppIcon(AppIcons.place, color: color),
              title: placeName(
                lesson.site.isEmpty ? lesson.siteAddress : lesson.site,
              ),
              subtitle: lesson.site.isEmpty || lesson.siteAddress.isEmpty
                  ? 'Apri nella mappa'
                  : placeName(lesson.siteAddress),
              trailing: const ExternalMark(),
              onPress: () =>
                  ref.read(linkOpenerProvider).openMap(lesson.mapQuery),
            ),
          ],
        ),
      if (lesson.teacher.isNotEmpty || lesson.teacherEmails.isNotEmpty)
        _teachers(context, ref, lesson),
      if (details.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader('Dettagli'),
            DetailRows(rows: details),
          ],
        ),
    ];

    return AppScaffold(
      body: SubjectPage(
        barTitle: lesson.type.isEmpty ? 'Lezione' : sentenceCase(lesson.type),
        title: courseTitle(lesson.courseName),
        subtitle: formatLongDay(lesson.start),
        tint: look.tintOf(context),
        icon: look.icon,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, block) in blocks.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.xxl),
              Appear(index: i, child: block),
            ],
          ],
        ),
      ),
    );
  }

  /// Who teaches, and writes to them. The portal gives names and addresses
  /// apart: with several, nothing says which is whose.
  static Widget _teachers(BuildContext context, WidgetRef ref, Lesson lesson) {
    final color = context.colors.primaryText;
    final emails = lesson.teacherEmails;
    void write(String email) => openLink(context, ref, mailUrl(email, lesson));
    final together = lesson.teacher.isNotEmpty && emails.length == 1;
    return AppTileGroup(
      label: emails.length > 1 ? 'Docenti' : 'Docente',
      children: [
        if (lesson.teacher.isNotEmpty)
          AppTile(
            leading: AppIcon(AppIcons.teacher, color: color),
            title: personName(lesson.teacher),
            subtitle: together ? emails.single : null,
            trailing: together ? const _MailMark() : null,
            onPress: together ? () => write(emails.single) : null,
          ),
        if (!together)
          for (final email in emails)
            AppTile(
              leading: AppIcon(AppIcons.mail, color: color),
              title: email,
              trailing: const ExternalMark(),
              onPress: () => write(email),
            ),
      ],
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
          if (lesson.siteAddress.isNotEmpty) placeName(lesson.siteAddress),
        ].where((p) => p.isNotEmpty).join(', '),
        notes: [
          if (lesson.type.isNotEmpty) sentenceCase(lesson.type),
          if (lesson.teacher.isNotEmpty) personName(lesson.teacher),
          ...lesson.notes.map(sentenceCase),
        ].join('\n'),
      );
}

/// At the end of a teacher's row, which writes to them.
class _MailMark extends StatelessWidget {
  const _MailMark();

  @override
  Widget build(BuildContext context) =>
      AppIcon(AppIcons.mail, size: 18, color: context.colors.mutedForeground);
}

/// A new email to [email] about the course of [lesson].
String mailUrl(String email, Lesson lesson) => Uri(
  scheme: 'mailto',
  path: email,
  query: 'subject=${Uri.encodeComponent(courseTitle(lesson.courseName))}',
).toString();
