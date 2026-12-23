import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/course_info_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/course_info/course_info_format.dart';
import 'package:open_statale/features/course_info/widgets/course_links.dart';
import 'package:open_statale/features/course_info/widgets/course_not_found.dart';
import 'package:open_statale/features/course_info/widgets/course_overview.dart';
import 'package:open_statale/features/course_info/widgets/course_texts.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/models/course_info.dart';

/// The page of a subject from www.unimi.it, for any academic year of the
/// catalog, with its MyAriel site and the Telegram group of the
/// StudentiUniMi network when they exist. Opened with [CourseInfoArgs] as
/// route argument.
class CourseInfoScreen extends ConsumerStatefulWidget {
  const CourseInfoScreen({super.key});

  @override
  ConsumerState<CourseInfoScreen> createState() => _CourseInfoScreenState();
}

enum _Tab {
  overview('Panoramica', AppIcons.services),
  program('Programma', AppIcons.exam),
  objectives('Obiettivi', AppIcons.goals);

  const _Tab(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _CourseInfoScreenState extends ConsumerState<CourseInfoScreen> {
  /// The year the student picked, null for the one shown first.
  int? _year;
  _Tab _tab = _Tab.overview;

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments! as CourseInfoArgs;
    final course = args.course;
    return ref
        .watch(teachingYearsProvider)
        .when(
          skipLoadingOnRefresh: true,
          loading: () => _page(args, child: const _Loading()),
          error: (_, __) => _page(
            args,
            child: ErrorState(
              onRetry: () => ref.invalidate(teachingYearsProvider),
            ),
          ),
          data: (known) {
            final year = _year ?? initialTeachingYear(known, course);
            return _yearPage(
              args,
              years: known.contains(year) ? known : [year, ...known],
              year: year,
            );
          },
        );
  }

  Widget _yearPage(
    CourseInfoArgs args, {
    required List<int> years,
    required int year,
  }) {
    final course = args.course;
    final provider = courseInfoProvider(course, year);
    final value = ref.watch(provider);
    final group = _studentsCourse(course, value.value);
    final otherDegree = ref.watch(otherDegreeProvider(course, year)).value;

    Widget page({List<_Tab> tabs = const [], required Widget child}) => _page(
      args,
      title: value.value?.title,
      years: years,
      year: year,
      note: otherDegree == null
          ? ''
          : 'Da un altro corso di laurea: $otherDegree',
      tabs: tabs,
      child: child,
    );

    return value.when(
      skipLoadingOnRefresh: false,
      loading: () => page(child: const _Loading()),
      error: (_, __) => page(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ErrorState(
              message:
                  'Impossibile caricare la pagina del corso da unimi.it. '
                  'Controlla la connessione e riprova.',
              onRetry: () => ref.invalidate(provider),
            ),
            // They don't depend on unimi.it.
            if (CourseLinks.any(value.value, group)) ...[
              const SizedBox(height: AppSpacing.xl),
              CourseLinks(info: value.value, group: group),
            ],
          ],
        ),
      ),
      data: (info) {
        if (info == null) {
          return page(
            child: Appear(
              child: CourseNotFound(
                course: course,
                year: year,
                onYear: _open,
                group: group,
              ),
            ),
          );
        }
        final tabs = [
          _Tab.overview,
          _Tab.program,
          if (CourseObjectives.has(info)) _Tab.objectives,
        ];
        return page(
          tabs: tabs,
          child: switch (_shown(tabs)) {
            _Tab.overview => CourseOverview(info: info, group: group),
            _Tab.program => Appear(
              child: CourseProgram(editions: info.editions),
            ),
            _Tab.objectives => Appear(child: CourseObjectives(info: info)),
          },
        );
      },
    );
  }

  /// The tab picked, or the first when this year doesn't have it.
  _Tab _shown(List<_Tab> tabs) => tabs.contains(_tab) ? _tab : _Tab.overview;

  void _open(int year) => setState(() => _year = year);

  Widget _page(
    CourseInfoArgs args, {
    String? title,
    List<int> years = const [],
    int? year,
    String note = '',
    List<_Tab> tabs = const [],
    required Widget child,
  }) {
    final name = args.course.name;
    final look = args.look ?? CourseLook.plain(context, name);
    final shown = _shown(tabs);
    return AppScaffold(
      body: SubjectPage(
        barTitle: 'Corso',
        title: prettyCourseName(title ?? name),
        tint: look.tintOf(context),
        icon: look.icon,
        years: year == null
            ? null
            : AppChoice(
                options: [for (final y in years) academicYearLabel(y)],
                selected: years.indexOf(year),
                onSelect: (i) => _open(years[i]),
              ),
        note: note,
        tabs: [
          for (final tab in tabs) SectionTab(label: tab.label, icon: tab.icon),
        ],
        index: tabs.isEmpty ? 0 : tabs.indexOf(shown),
        onTab: (i) => setState(() => _tab = tabs[i]),
        section: (year, shown),
        child: child,
      ),
    );
  }

  /// The StudentiUniMi course, by the name the student knows, else by the
  /// name on the university site. Null while loading or on failure: the
  /// page works without it.
  StudentsCourse? _studentsCourse(CourseRef course, CourseInfo? info) {
    final byName = ref.watch(studentsCourseProvider(course.name)).value;
    if (byName != null || info == null || info.title == course.name) {
      return byName;
    }
    return ref.watch(studentsCourseProvider(info.title)).value;
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppSkeleton(height: 190, radius: AppRadii.lg),
      SizedBox(height: AppSpacing.xxl),
      AppSkeleton(height: 220, radius: AppRadii.lg),
    ],
  );
}
