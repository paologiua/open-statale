import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/course_info_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/course_info/course_info_format.dart';
import 'package:open_statale/features/exam_sessions/exam_sessions_screen.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/services/link_opener.dart';

/// The page of a subject from www.unimi.it, for any academic year of the
/// catalog, with its MyAriel site and the Telegram group of the
/// StudentiUniMi network when they exist. Opened with a [CourseRef] as
/// route argument.
class CourseInfoScreen extends ConsumerStatefulWidget {
  const CourseInfoScreen({super.key});

  @override
  ConsumerState<CourseInfoScreen> createState() => _CourseInfoScreenState();
}

class _CourseInfoScreenState extends ConsumerState<CourseInfoScreen> {
  /// The year the student picked, null for the one shown first.
  int? _year;

  @override
  Widget build(BuildContext context) {
    final course = ModalRoute.of(context)!.settings.arguments! as CourseRef;
    return AppScaffold(
      header: const AppDetailHeader(title: 'Corso'),
      body: AsyncValueView(
        value: ref.watch(teachingYearsProvider),
        loading: (_) => const ListSkeleton(),
        onRetry: () => ref.invalidate(teachingYearsProvider),
        data: (context, years) {
          final year = _year ?? initialTeachingYear(years, course);
          return _CourseInfoBody(
            course: course,
            years: years.contains(year) ? years : [year, ...years],
            year: year,
            onYear: (y) => setState(() => _year = y),
          );
        },
      ),
    );
  }
}

class _CourseInfoBody extends ConsumerWidget {
  const _CourseInfoBody({
    required this.course,
    required this.years,
    required this.year,
    required this.onYear,
  });

  final CourseRef course;
  final List<int> years;
  final int year;
  final ValueChanged<int> onYear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = courseInfoProvider(course, year);
    final value = ref.watch(provider);
    final info = value.value;
    final group = _studentsCourse(ref, info);
    final otherDegree = ref.watch(otherDegreeProvider(course, year)).value;

    final children = <Widget>[
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (course.code.isNotEmpty) ...[
            AppText.caption(course.code),
            const SizedBox(height: AppSpacing.xs),
          ],
          AppText.headline(prettyCourseName(info?.title ?? course.name)),
          if (otherDegree != null) ...[
            const SizedBox(height: AppSpacing.xs),
            AppText(
              'Da un altro corso di laurea: $otherDegree',
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.muted,
            ),
          ],
        ],
      ),
      _YearPicker(years: years, selected: year, onSelect: onYear),
      ...value.when(
        skipLoadingOnRefresh: false,
        loading: () => const [
          AppSkeleton(height: 96, radius: AppRadii.lg),
          AppSkeleton(height: 220, radius: AppRadii.lg),
        ],
        error: (_, __) => [
          ErrorState(
            message:
                'Impossibile caricare la pagina del corso da unimi.it. '
                'Controlla la connessione e riprova.',
            onRetry: () => ref.invalidate(provider),
          ),
        ],
        data: (info) => info == null
            ? [_NotFound(course: course, year: year, onYear: onYear)]
            : _sections(context, info),
      ),
      if (_links(info, group) case final links when links.isNotEmpty)
        AppTileGroup(
          label: 'Link',
          children: [
            for (final link in links)
              AppTile(
                leading: AppIcon(link.icon, color: context.colors.primaryText),
                title: link.title,
                subtitle: link.subtitle,
                trailing: const AppIcon(AppIcons.link, size: 18),
                onPress: () => _openLink(context, ref, link.url),
              ),
          ],
        ),
    ];

    return ListView.separated(
      padding: listPagePadding,
      itemCount: children.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (_, i) => Appear(index: i, child: children[i]),
    );
  }

  /// The StudentiUniMi course, by the name the student knows, else by the
  /// name on the university site. Null while loading or on failure: the
  /// page works without it.
  StudentsCourse? _studentsCourse(WidgetRef ref, CourseInfo? info) {
    final byName = ref.watch(studentsCourseProvider(course.name)).value;
    if (byName != null || info == null || info.title == course.name) {
      return byName;
    }
    return ref.watch(studentsCourseProvider(info.title)).value;
  }

  List<Widget> _sections(BuildContext context, CourseInfo info) {
    final colors = context.colors;
    final facts = [
      if (info.cfu.isNotEmpty) '${info.cfu} CFU',
      if (info.hours.isNotEmpty) '${info.hours} ore',
      if (info.ssd.isNotEmpty) info.ssd,
      if (info.language.isNotEmpty) info.language,
    ];
    return [
      AppCard(
        tint: colors.violet,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              info.academicYear.isEmpty
                  ? 'A.A. ${academicYearLabel(year)}'
                  : 'A.A. ${info.academicYear}',
              variant: AppTextVariant.caption,
              color: colors.violet.foreground,
            ),
            if (facts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              AppText(
                facts.join(' · '),
                variant: AppTextVariant.bodyStrong,
                color: colors.violet.foreground,
              ),
            ],
            for (final line in [
              if (info.period.isNotEmpty) info.period,
              [
                info.assessment,
                info.grading,
              ].where((s) => s.isNotEmpty).join(' · '),
            ])
              if (line.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                AppText(line, color: colors.violet.foreground),
              ],
          ],
        ),
      ),
      if (info.objectives.isNotEmpty)
        _TextCard(title: 'Obiettivi del corso', paragraphs: info.objectives),
      if (info.outcomes.isNotEmpty)
        _TextCard(
          title: 'Risultati di apprendimento attesi',
          paragraphs: info.outcomes,
        ),
      for (final edition in info.editions)
        _EditionCard(edition: edition, single: info.editions.length == 1),
      if (info.teachers.isNotEmpty)
        AppTileGroup(
          label: info.teachers.length == 1 ? 'Docente' : 'Docenti',
          children: [
            for (final t in info.teachers)
              AppTile(
                leading: AppIcon(AppIcons.teacher, color: colors.primaryText),
                title: t.name,
                subtitle: t.officeHours.isEmpty
                    ? null
                    : 'Ricevimento: ${t.officeHours.join(' · ')}',
                showChevron: false,
              ),
          ],
        ),
      if (info.degreeCourses.isNotEmpty)
        _TextCard(
          title: 'Corsi di laurea che lo usano',
          paragraphs: info.degreeCourses,
          muted: true,
        ),
    ];
  }

  /// Where to go from here: the course's sites, its Telegram group, its
  /// page on the university site.
  List<_Link> _links(CourseInfo? info, StudentsCourse? group) {
    final sites = info?.teachingSites ?? const <CourseLink>[];
    final ariel = group?.arielLinks ?? const <CourseLink>[];
    final teachers = info?.teachers ?? const <CourseTeacher>[];
    return [
      for (final site in sites)
        _Link(
          icon: AppIcons.teachingSite,
          title: _isMyAriel(site.url) ? 'MyAriel' : 'Sito del corso',
          subtitle: withAccents(site.label),
          url: site.url,
        ),
      // Older sites, from the students: only when the university lists none.
      if (sites.isEmpty)
        for (final site in ariel)
          _Link(
            icon: AppIcons.teachingSite,
            title: 'Ariel',
            subtitle: '${Uri.parse(site.url).host} · da StudentiUniMi',
            url: site.url,
          ),
      if (group != null && group.telegramUrl.isNotEmpty)
        _Link(
          icon: AppIcons.telegram,
          title: 'Gruppo Telegram',
          subtitle: group.groupTitle.isEmpty
              ? 'Network StudentiUniMi'
              : group.groupTitle,
          url: group.telegramUrl,
        ),
      for (final t in teachers)
        if (t.website.isNotEmpty)
          _Link(
            icon: AppIcons.website,
            title: 'Sito di ${t.name}',
            subtitle: Uri.tryParse(t.website)?.host ?? t.website,
            url: t.website,
          ),
      if (info != null)
        _Link(
          icon: AppIcons.website,
          title: 'Pagina su unimi.it',
          subtitle:
              'A.A. ${info.academicYear.isEmpty ? academicYearLabel(year) : info.academicYear}',
          url: info.url,
        ),
    ];
  }

  static bool _isMyAriel(String url) =>
      Uri.tryParse(url)?.host == 'myariel.unimi.it';
}

/// Opens [url] outside the app, or says it can't be opened.
Future<void> _openLink(BuildContext context, WidgetRef ref, String url) async {
  final opened = await ref.read(linkOpenerProvider).open(url);
  if (!opened && context.mounted) {
    await showAppDialog(
      context: context,
      icon: AppIcons.error,
      title: 'Impossibile aprire il link',
      message: url,
    );
  }
}

class _Link {
  const _Link({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.url,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String url;
}

/// Says that the catalog of [year] doesn't have the course, and offers the
/// most recent year that has it.
class _NotFound extends ConsumerWidget {
  const _NotFound({
    required this.course,
    required this.year,
    required this.onYear,
  });

  final CourseRef course;
  final int year;
  final ValueChanged<int> onYear;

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmptyState(
          icon: AppIcons.courseInfo,
          title: nowhere
              ? 'Corso non trovato'
              : 'Non presente nel ${academicYearLabel(year)}',
          message: nowhere
              ? 'In nessun anno del catalogo di unimi.it c’è un '
                    'insegnamento che corrisponda con certezza a questo corso.'
              : 'Nel catalogo di questo anno non c’è un insegnamento che '
                    'corrisponda con certezza a questo corso.',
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
        if (found != null) ...[
          const SizedBox(height: AppSpacing.md),
          AppTileGroup(
            children: [
              AppTile(
                leading: AppIcon(
                  AppIcons.courseInfo,
                  color: context.colors.primaryText,
                ),
                title: 'Apri il ${academicYearLabel(found)}',
                subtitle: 'L’anno più recente in cui c’è questo corso',
                onPress: () => onYear(found),
              ),
            ],
          ),
        ],
        if (renamed != null) ...[
          const SizedBox(height: AppSpacing.lg),
          AppTileGroup(
            label: 'Potrebbe essere',
            children: [
              AppTile(
                leading: AppIcon(
                  AppIcons.search,
                  color: context.colors.primaryText,
                ),
                title: prettyCourseName(renamed.label),
                subtitle:
                    'Stesso docente e obiettivi quasi uguali: chiedi '
                    'conferma al docente',
                onPress: () => Navigator.of(context).pushNamed(
                  '/course-info',
                  arguments: CourseRef(
                    name: renamed.label,
                    teacher: teacher?.name ?? '',
                  ),
                ),
              ),
            ],
          ),
        ],
        if (sessions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          AppTileGroup(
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
        ],
        if (teacher != null) ...[
          const SizedBox(height: AppSpacing.lg),
          AppTileGroup(
            label: 'Docente',
            children: [
              AppTile(
                leading: AppIcon(
                  AppIcons.teacher,
                  color: context.colors.primaryText,
                ),
                title: teacher.name,
                subtitle: 'Contatti e corsi su unimi.it',
                trailing: const AppIcon(AppIcons.link, size: 18),
                onPress: () => _openLink(context, ref, teacher.url),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// "08/01/2027 · Orale · ore 14:30".
String _sessionTitle(ExamSession session) => [
  session.date,
  if (session.kind.isNotEmpty) titleCase(session.kind),
  if (session.time.isNotEmpty) 'ore ${session.time}',
].join(' · ');

/// Who presides over it, where it is and where registration stands.
String _sessionDetails(ExamSession session) => [
  if (session.president.isNotEmpty) titleCase(session.president),
  if (session.place.isNotEmpty) session.place,
  registrationStatus(session),
].where((s) => s.isNotEmpty).join(' · ');

/// The academic years as chips that scroll sideways, most recent first.
class _YearPicker extends StatelessWidget {
  const _YearPicker({
    required this.years,
    required this.selected,
    required this.onSelect,
  });

  final List<int> years;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: AppSpacing.touchTarget,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: years.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          final year = years[i];
          final isSelected = year == selected;
          return Semantics(
            selected: isSelected,
            label: 'Anno accademico ${academicYearLabel(year)}',
            excludeSemantics: true,
            child: AppPressable(
              onPress: () => onSelect(year),
              child: AnimatedContainer(
                duration: AppMotion.fast,
                curve: AppMotion.enter,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: isSelected ? colors.primary : colors.card,
                  borderRadius: AppRadii.pillAll,
                  border: Border.all(
                    color: isSelected ? colors.primary : colors.border,
                  ),
                ),
                child: AppText(
                  academicYearLabel(year),
                  variant: AppTextVariant.label,
                  color: isSelected ? colors.onPrimary : colors.foreground,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A card with a title and paragraphs.
class _TextCard extends StatelessWidget {
  const _TextCard({
    required this.title,
    required this.paragraphs,
    this.muted = false,
  });

  final String title;
  final List<String> paragraphs;
  final bool muted;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(title, variant: AppTextVariant.title),
        for (final p in paragraphs) ...[
          const SizedBox(height: AppSpacing.sm),
          AppText(
            p,
            variant: muted ? AppTextVariant.bodySmall : AppTextVariant.body,
            tone: muted ? AppTextTone.muted : null,
          ),
        ],
      ],
    ),
  );
}

/// An edition with its responsible teacher, period and the sections of its
/// program, each closed at first. The program of a single edition starts
/// open.
class _EditionCard extends StatelessWidget {
  const _EditionCard({required this.edition, required this.single});

  final CourseEdition edition;
  final bool single;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (edition.coordinator.isNotEmpty)
        'Responsabile: ${edition.coordinator}',
      if (edition.period.isNotEmpty) edition.period,
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(AppIcons.editions, color: context.colors.primaryText),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppText(
                  single ? 'Programma e organizzazione' : edition.name,
                  variant: AppTextVariant.title,
                ),
              ),
            ],
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            AppText(
              details.join(' · '),
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.muted,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (edition.sections.isEmpty)
            const AppText(
              'Il programma di questa edizione non è ancora pubblicato.',
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.muted,
            ),
          for (final (i, section) in edition.sections.indexed)
            ExpandableSection(
              title: section.title,
              initiallyOpen: single && i == 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final p in section.paragraphs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: AppText(p),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
