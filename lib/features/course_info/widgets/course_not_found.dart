import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/course_info_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/exam_sessions/exam_sessions_screen.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/external_mark.dart';
import 'package:open_statale/features/shared/open_link.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/exam_session.dart';

/// Says that the catalog of [year] doesn't have the course, and offers the
/// most recent year that has it.
class CourseNotFound extends ConsumerWidget {
  const CourseNotFound({
    super.key,
    required this.course,
    required this.year,
    required this.onYear,
    this.group,
  });

  final CourseRef course;
  final int year;
  final ValueChanged<int> onYear;
  final StudentsCourse? group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latest = ref.watch(latestTeachingYearProvider(course, year));
    final found = latest.value;
    final nowhere = latest.hasValue && found == null;
    // Extras: without them the page only says less.
    final exam = ref.watch(courseExamProvider(course)).value;
    final sessions = exam?.upcoming() ?? const <ExamSession>[];
    final teacher = ref.watch(courseTeacherPageProvider(course, year)).value;
    final renamed = ref.watch(renamedCourseProvider(course, year)).value;
    final telegram = group?.telegramUrl ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StateMessage(
          title: nowhere
              ? 'Corso non trovato'
              : 'Non c’è nel ${academicYearLabel(year)}',
          message: nowhere
              ? 'In nessun anno del catalogo di unimi.it c’è un '
                    'insegnamento che corrisponda con certezza a questo corso.'
              : 'Nel catalogo di questo anno non c’è un insegnamento che '
                    'corrisponda con certezza a questo corso.',
          actionLabel: found == null
              ? null
              : 'Apri il ${academicYearLabel(found)}',
          onAction: found == null ? null : () => onYear(found),
        ),
        if (latest.isLoading) ...[
          const SizedBox(height: AppSpacing.md),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppSpinner(size: AppSpinnerSize.sm),
              SizedBox(width: AppSpacing.sm),
              AppText(
                'Cerco negli altri anni…',
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
            ],
          ),
        ],
        if (renamed != null) ...[
          const SizedBox(height: AppSpacing.xl),
          Appear(
            key: const ValueKey('renamed'),
            child: AppTileGroup(
              label: 'Potrebbe essere',
              children: [
                AppTile(
                  leading: AppIcon(
                    AppIcons.search,
                    color: context.colors.primaryText,
                  ),
                  title: courseTitle(renamed.label),
                  subtitle:
                      'Stesso docente e obiettivi quasi uguali: chiedi '
                      'conferma al docente',
                  onPress: () => Navigator.of(context).pushNamed(
                    '/course-info',
                    arguments: CourseInfoArgs(
                      CourseRef(
                        name: renamed.label,
                        teacher: teacher?.name ?? '',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (sessions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Appear(
            key: const ValueKey('sessions'),
            child: AppTileGroup(
              label: 'Prossimi appelli',
              children: [
                for (final session in sessions)
                  AppTile(
                    leading: AppIcon(
                      AppIcons.examSessions,
                      color: context.colors.primaryText,
                    ),
                    title: _sessionTitle(session),
                    subtitle: _sessionDetails(session),
                    showChevron: false,
                  ),
              ],
            ),
          ),
        ],
        if (teacher != null || telegram.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Appear(
            key: const ValueKey('contacts'),
            child: AppTileGroup(
              label: 'Contatti',
              children: [
                if (teacher != null)
                  AppTile(
                    leading: AppIcon(
                      AppIcons.teacher,
                      color: context.colors.primaryText,
                    ),
                    title: personName(teacher.name),
                    subtitle: 'Contatti e corsi su unimi.it',
                    trailing: const ExternalMark(),
                    onPress: () => openLink(context, ref, teacher.url),
                  ),
                if (telegram.isNotEmpty)
                  AppTile(
                    leading: AppIcon(
                      AppIcons.telegram,
                      color: context.colors.primaryText,
                    ),
                    title: 'Gruppo Telegram',
                    subtitle: group!.groupTitle.isEmpty
                        ? 'Network StudentiUniMi'
                        : group!.groupTitle,
                    trailing: const ExternalMark(),
                    onPress: () => openLink(context, ref, telegram),
                  ),
              ],
            ),
          ),
        ],
        // Sites the students know: the university has no page here.
        if (group?.arielLinks case final sites? when sites.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Appear(
            key: const ValueKey('sites'),
            child: AppTileGroup(
              label: 'Siti del corso',
              children: [
                for (final site in sites)
                  AppTile(
                    leading: AppIcon(
                      AppIcons.teachingSite,
                      color: context.colors.primaryText,
                    ),
                    title: 'Ariel',
                    subtitle: '${Uri.parse(site.url).host} · da StudentiUniMi',
                    trailing: const ExternalMark(),
                    onPress: () => openLink(context, ref, site.url),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// "08/01/2027 · Orale · ore 14:30".
String _sessionTitle(ExamSession session) => [
  session.date,
  if (session.kind.isNotEmpty) sentenceCase(session.kind),
  if (session.time.isNotEmpty) 'ore ${session.time}',
].join(' · ');

/// Who presides over it, where it is and where registration stands.
String _sessionDetails(ExamSession session) => [
  if (session.president.isNotEmpty) personName(session.president),
  if (session.place.isNotEmpty) placeName(session.place),
  registrationStatus(session),
].where((s) => s.isNotEmpty).join(' · ');
