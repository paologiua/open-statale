import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/course_info_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/course_info/course_info_format.dart';
import 'package:open_statale/features/exam_sessions/exam_sessions_screen.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/open_link.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/exam_session.dart';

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
    return ref
        .watch(teachingYearsProvider)
        .when(
          skipLoadingOnRefresh: true,
          loading: () => _CoursePage(
            course: course,
            children: const [
              AppSkeleton(height: 44, radius: AppRadii.lg),
              AppSkeleton(height: 114, radius: AppRadii.lg),
              AppSkeleton(height: 220, radius: AppRadii.lg),
            ],
          ),
          error: (_, __) => _CoursePage(
            course: course,
            children: [
              ErrorState(onRetry: () => ref.invalidate(teachingYearsProvider)),
            ],
          ),
          data: (years) {
            final year = _year ?? initialTeachingYear(years, course);
            return _CourseInfoBody(
              course: course,
              years: years.contains(year) ? years : [year, ...years],
              year: year,
              onYear: (y) => setState(() => _year = y),
            );
          },
        );
  }
}

/// The page with the name of [course], or the [title] unimi.it gives it.
class _CoursePage extends StatelessWidget {
  const _CoursePage({required this.course, this.title, required this.children});

  final CourseRef course;
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppScaffold(
    body: BandDetailPage(
      color: context.colors.artPeach,
      context: [
        'Informazioni sul corso',
        if (course.code.isNotEmpty) course.code,
      ].join(' · '),
      title: prettyCourseName(title ?? course.name),
      children: children,
    ),
  );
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

    final actions = _actions(context, ref, info, group);

    final children = <Widget>[
      if (otherDegree != null)
        AppText(
          'Da un altro corso di laurea: $otherDegree',
          variant: AppTextVariant.bodySmall,
          tone: AppTextTone.muted,
        ),
      _YearPicker(years: years, selected: year, onSelect: onYear),
      ...value.when(
        skipLoadingOnRefresh: false,
        loading: () => const [
          AppSkeleton(height: 114, radius: AppRadii.lg),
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
            ? [
                _NotFound(
                  course: course,
                  year: year,
                  onYear: onYear,
                  group: group,
                ),
              ]
            : [
                if (_facts(context, info) case final facts?) facts,
                if (actions.isNotEmpty) QuickActions(actions: actions),
                ..._sections(context, ref, info, group),
              ],
      ),
      // The group doesn't depend on unimi.it: it is there also when the
      // page of the course can't be loaded.
      if (value.hasError && !value.isLoading && actions.isNotEmpty)
        QuickActions(actions: actions),
    ];

    return _CoursePage(
      course: course,
      title: info?.title,
      children: [
        for (final (i, child) in children.indexed)
          Appear(index: i, child: child),
      ],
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

  /// The credits and the hours, or the one the page has with the sector.
  Widget? _facts(BuildContext context, CourseInfo info) {
    final colors = context.colors;
    if (info.cfu.isEmpty || info.hours.isEmpty) return null;
    return FactPair(
      Fact(
        label: 'Crediti',
        value: info.cfu,
        note: info.ssd,
        tint: colors.violet,
      ),
      Fact(
        label: 'Ore',
        value: info.hours,
        note: _capitalize(info.period),
        tint: colors.sun,
      ),
    );
  }

  /// The first places to go from here: the site of the course, its Telegram
  /// group, its page on the university site.
  List<QuickAction> _actions(
    BuildContext context,
    WidgetRef ref,
    CourseInfo? info,
    StudentsCourse? group,
  ) {
    final colors = context.colors;
    return [
      if (info?.teachingSites.firstOrNull case final site?)
        QuickAction(
          label: _isMyAriel(site.url) ? 'MyAriel' : 'Sito del corso',
          icon: AppIcons.teachingSite,
          tint: colors.mint,
          onPress: () => openLink(context, ref, site.url),
        ),
      if (group != null && group.telegramUrl.isNotEmpty)
        QuickAction(
          label: 'Telegram',
          icon: AppIcons.telegram,
          tint: colors.sky,
          onPress: () => openLink(context, ref, group.telegramUrl),
        ),
      if (info != null)
        QuickAction(
          label: 'unimi.it',
          icon: AppIcons.website,
          tint: colors.peach,
          onPress: () => openLink(context, ref, info.url),
        ),
    ];
  }

  List<Widget> _sections(
    BuildContext context,
    WidgetRef ref,
    CourseInfo info,
    StudentsCourse? group,
  ) {
    final colors = context.colors;
    final pair = info.cfu.isNotEmpty && info.hours.isNotEmpty;
    final sites = _otherSites(info, group);
    final facts = [
      if (!pair) ...[
        if (info.cfu.isNotEmpty)
          InfoEntry('Crediti', info.cfu, icon: AppIcons.award),
        if (info.hours.isNotEmpty)
          InfoEntry('Ore', info.hours, icon: AppIcons.time),
        if (info.ssd.isNotEmpty)
          InfoEntry('Settore', info.ssd, icon: AppIcons.badge),
        if (info.period.isNotEmpty)
          InfoEntry('Periodo', info.period, icon: AppIcons.calendar),
      ],
      if (info.assessment.isNotEmpty)
        InfoEntry(
          info.grading.isEmpty ? 'Verifica' : _capitalize(info.grading),
          info.assessment,
          icon: AppIcons.exam,
        ),
      if (info.language.isNotEmpty)
        InfoEntry('Lingua', info.language, icon: AppIcons.language),
      for (final degree in info.degreeCourses) _degree(degree),
      InfoEntry(
        'Anno accademico',
        info.academicYear.isEmpty ? academicYearLabel(year) : info.academicYear,
        icon: AppIcons.calendar,
      ),
    ];
    return [
      for (final edition in info.editions)
        _Edition(edition: edition, single: info.editions.length == 1),
      if (info.objectives.isNotEmpty || info.outcomes.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader('Obiettivi'),
            ExpandableGroup(
              children: [
                for (final (title, paragraphs) in [
                  ('Obiettivi del corso', info.objectives),
                  ('Risultati di apprendimento attesi', info.outcomes),
                ])
                  if (paragraphs.isNotEmpty)
                    ExpandableSection(
                      title: title,
                      child: _Paragraphs(paragraphs),
                    ),
              ],
            ),
          ],
        ),
      if (info.teachers.isNotEmpty)
        AppTileGroup(
          label: info.teachers.length == 1 ? 'Docente' : 'Docenti',
          children: [
            for (final t in info.teachers) ...[
              AppTile(
                leading: AppIcon(AppIcons.teacher, color: colors.primaryText),
                title: t.name,
                subtitle: t.officeHours.isEmpty
                    ? null
                    : 'Ricevimento: ${t.officeHours.join(' · ')}',
                showChevron: false,
              ),
              if (t.website.isNotEmpty)
                AppTile(
                  leading: AppIcon(AppIcons.website, color: colors.primaryText),
                  title: info.teachers.length == 1
                      ? 'Sito del docente'
                      : 'Sito di ${t.name}',
                  subtitle: Uri.tryParse(t.website)?.host ?? t.website,
                  trailing: const AppIcon(AppIcons.link, size: 18),
                  onPress: () => openLink(context, ref, t.website),
                ),
            ],
          ],
        ),
      if (sites.isNotEmpty)
        AppTileGroup(
          label: 'Altri siti del corso',
          children: [
            for (final site in sites)
              AppTile(
                leading: AppIcon(
                  AppIcons.teachingSite,
                  color: colors.primaryText,
                ),
                title: site.label,
                subtitle: site.note,
                trailing: const AppIcon(AppIcons.link, size: 18),
                onPress: () => openLink(context, ref, site.url),
              ),
          ],
        ),
      InfoTileGroup(label: 'Dettagli', entries: facts),
    ];
  }

  /// "Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26": the
  /// degree course, and who it is for below.
  static InfoEntry _degree(String text) {
    final cut = text.indexOf('-immatricolati');
    return InfoEntry(
      cut < 0 ? 'Corso di laurea' : 'I${text.substring(cut + 2)}',
      cut < 0 ? text : text.substring(0, cut),
      icon: AppIcons.career,
    );
  }

  /// The sites after the first, which is an action. Without any, the older
  /// ones the students know.
  static List<({String label, String note, String url})> _otherSites(
    CourseInfo info,
    StudentsCourse? group,
  ) => [
    for (final site in info.teachingSites.skip(1))
      (
        label: _isMyAriel(site.url) ? 'MyAriel' : 'Sito del corso',
        note: withAccents(site.label),
        url: site.url,
      ),
    if (info.teachingSites.isEmpty)
      for (final site in group?.arielLinks ?? const <CourseLink>[])
        (
          label: 'Ariel',
          note: '${Uri.parse(site.url).host} · da StudentiUniMi',
          url: site.url,
        ),
  ];

  static bool _isMyAriel(String url) =>
      Uri.tryParse(url)?.host == 'myariel.unimi.it';
}

/// Says that the catalog of [year] doesn't have the course, and offers the
/// most recent year that has it.
class _NotFound extends ConsumerWidget {
  const _NotFound({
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
          const SizedBox(height: AppSpacing.xl),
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
        if (teacher != null || telegram.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          AppTileGroup(
            label: 'Contatti',
            children: [
              if (teacher != null)
                AppTile(
                  leading: AppIcon(
                    AppIcons.teacher,
                    color: context.colors.primaryText,
                  ),
                  title: teacher.name,
                  subtitle: 'Contatti e corsi su unimi.it',
                  trailing: const AppIcon(AppIcons.link, size: 18),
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
                  trailing: const AppIcon(AppIcons.link, size: 18),
                  onPress: () => openLink(context, ref, telegram),
                ),
            ],
          ),
        ],
        // Sites the students know: the university has no page here.
        if (group?.arielLinks case final sites? when sites.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          AppTileGroup(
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
                  trailing: const AppIcon(AppIcons.link, size: 18),
                  onPress: () => openLink(context, ref, site.url),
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
        // To the edges of the page while scrolling.
        clipBehavior: Clip.none,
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

String _capitalize(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Paragraphs as unimi.it writes them, where lists are lines starting with
/// a star or a dash.
class _Paragraphs extends StatelessWidget {
  const _Paragraphs(this.paragraphs);

  final List<String> paragraphs;

  static final _bullet = RegExp(r'^[*•-]\s+');

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, p) in paragraphs.indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.sm),
        if (_bullet.firstMatch(p) case final match?)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ExcludeSemantics(child: AppText('•')),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: AppText(p.substring(match.end))),
            ],
          )
        else
          AppText(p),
      ],
    ],
  );
}

/// An edition with its responsible teacher, period and the sections of its
/// program, each closed at first. The program of a single edition starts
/// open.
class _Edition extends StatelessWidget {
  const _Edition({required this.edition, required this.single});

  final CourseEdition edition;
  final bool single;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (edition.coordinator.isNotEmpty)
        'Responsabile: ${edition.coordinator}',
      if (edition.period.isNotEmpty) edition.period,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(single ? 'Programma e organizzazione' : edition.name),
        if (details.isNotEmpty) ...[
          AppText(
            details.join(' · '),
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (edition.sections.isEmpty)
          const AppText(
            'Il programma di questa edizione non è ancora pubblicato.',
            tone: AppTextTone.muted,
          )
        else
          ExpandableGroup(
            children: [
              for (final (i, section) in edition.sections.indexed)
                ExpandableSection(
                  title: section.title,
                  initiallyOpen: single && i == 0,
                  child: _Paragraphs(section.paragraphs),
                ),
            ],
          ),
      ],
    );
  }
}
