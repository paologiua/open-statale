import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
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
    final tint = courseTint(context, lesson.courseCode);
    final links = ref.read(linkOpenerProvider);
    final facts = [
      InfoEntry('Giorno', formatLongDay(lesson.start), icon: AppIcons.calendar),
      InfoEntry(
        'Orario',
        formatTimeRange(lesson.start, lesson.end),
        icon: AppIcons.time,
      ),
      if (lesson.room.isNotEmpty)
        InfoEntry(
          lesson.roomCapacity > 0
              ? 'Aula · ${lesson.roomCapacity} posti'
              : 'Aula',
          lesson.room,
          icon: AppIcons.room,
        ),
      if (lesson.site.isNotEmpty || lesson.siteAddress.isNotEmpty)
        InfoEntry(
          lesson.siteAddress.isEmpty ? 'Sede' : lesson.siteAddress,
          lesson.site.isEmpty ? lesson.siteAddress : lesson.site,
          icon: AppIcons.place,
        ),
      if (lesson.teacher.isNotEmpty)
        InfoEntry(
          lesson.teacherEmails.isEmpty
              ? 'Docente'
              : lesson.teacherEmails.join(', '),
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
    final over = lesson.end.isBefore(DateTime.now());

    final sections = <Widget>[
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (lesson.type.isNotEmpty)
                AppBadge(label: lesson.type, tint: tint),
              if (lesson.cancelled)
                AppBadge(label: 'Annullata', tint: colors.amber),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppText.headline(courseTitle(lesson.courseName)),
        ],
      ),
      if (lesson.cancelled)
        AppCard(
          tint: colors.amber,
          child: AppText(
            'Questa lezione è stata annullata.',
            color: colors.amber.foreground,
          ),
        ),
      InfoTileGroup(label: 'Dettagli', entries: facts),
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
      if (lesson.notes.isNotEmpty)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppIcon(AppIcons.note, color: colors.primaryText),
                  const SizedBox(width: AppSpacing.sm),
                  const AppText('Note', variant: AppTextVariant.title),
                ],
              ),
              for (final note in lesson.notes) ...[
                const SizedBox(height: AppSpacing.sm),
                AppText(note),
              ],
            ],
          ),
        ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final link in lesson.onlineLinks) ...[
            AppButton(
              label: 'Segui online',
              icon: AppIcons.online,
              onPress: () => links.open(link),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (!over && !lesson.cancelled) ...[
            AppButton(
              label: 'Aggiungi al calendario',
              icon: AppIcons.addToCalendar,
              variant: AppButtonVariant.outline,
              onPress: () => _addToCalendar(ref, lesson),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (lesson.mapQuery.isNotEmpty) ...[
            AppButton(
              label: 'Apri la mappa',
              icon: AppIcons.place,
              variant: AppButtonVariant.outline,
              onPress: () => links.openMap(lesson.mapQuery),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          for (final email in lesson.teacherEmails) ...[
            AppButton(
              label: lesson.teacherEmails.length == 1
                  ? 'Scrivi al docente'
                  : 'Scrivi a $email',
              icon: AppIcons.mail,
              variant: AppButtonVariant.outline,
              onPress: () => links.open(mailUrl(email, lesson)),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    ];

    return AppScaffold(
      header: const AppDetailHeader(title: 'Lezione'),
      body: ListView.separated(
        padding: listPagePadding,
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
        itemBuilder: (_, i) => Appear(index: i, child: sections[i]),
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
