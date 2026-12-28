import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/timetable_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/timetable.dart';

/// The courses of the timetable: those of the study plan, each of which
/// can be hidden, those the student added, and a search over every course
/// of the university to add more.
class TimetableCoursesSection extends ConsumerStatefulWidget {
  const TimetableCoursesSection({super.key});

  @override
  ConsumerState<TimetableCoursesSection> createState() =>
      _TimetableCoursesSectionState();
}

class _TimetableCoursesSectionState
    extends ConsumerState<TimetableCoursesSection> {
  String _query = '';

  /// Results shown at most: the catalog has thousands of courses.
  static const _maxResults = 30;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(timetableCoursesProvider);
    final selection = loadedSelection(value);
    // Until it is known, nothing here could be changed.
    if (selection == null) {
      return value.isLoading
          ? const AppSkeleton(height: 240, radius: AppRadii.lg)
          : ErrorState(
              title: 'Corsi non disponibili',
              message:
                  'Per ritrovare i corsi che hai scelto serve la tua '
                  'matricola, ma unimia non risponde come dovrebbe. Riprova '
                  'tra poco.',
              onRetry: () => reloadTimetable(ref),
            );
    }
    final query = _query.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Appear(
          child: AppSearchField(
            label: 'Aggiungi un corso',
            hint: 'Nome, docente o codice',
            onChange: (text) => setState(() => _query = text),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (query.length >= 3)
          _SearchResults(
            query: query,
            selection: selection,
            maxResults: _maxResults,
          )
        else
          _PlanCourses(selection: selection),
      ],
    );
  }
}

/// The icon of a course in its colour.
Widget _icon(BuildContext context, String name, String code) =>
    AppDuotoneTile(courseIcon(name), tint: courseTint(context, code));

/// The courses the student added, each of which goes away with a tap.
class _ExtraCourses extends ConsumerWidget {
  const _ExtraCourses({required this.courses});

  final List<TimetableCourse> courses;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppTileGroup(
    label: 'Altri corsi',
    description:
        'Corsi fuori dal piano che hai aggiunto. Tocca un corso per '
        'toglierlo.',
    children: [
      for (final course in courses)
        AppTile(
          leading: _icon(context, course.name, course.code),
          title: courseTitle(course.name),
          subtitle: _details(course),
          showChevron: false,
          // The whole row is the button: screen readers read the tile as
          // one element.
          onPress: () =>
              ref.read(timetableCoursesProvider.notifier).remove(course),
          trailing: AppIcon(
            AppIcons.remove,
            color: context.colors.mutedForeground,
          ),
        ),
    ],
  );
}

/// "P. Boldi · primo quadrimestre".
String _details(TimetableCourse course) => [
  if (course.teacher.isNotEmpty) personName(course.teacher),
  if (course.period.isNotEmpty) course.period.toLowerCase(),
].join(' · ');

class _PlanCourses extends ConsumerWidget {
  const _PlanCourses({required this.selection});

  final TimetableSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _plan(context, ref),
      // Also when the plan can't be loaded.
      if (selection.extra.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xl),
        Appear(
          key: const ValueKey('extra'),
          index: 1,
          child: _ExtraCourses(courses: selection.extra),
        ),
      ],
      ..._unmatched(context, ref),
    ],
  );

  Widget _plan(BuildContext context, WidgetRef ref) => AsyncValueView(
    value: ref.watch(planTimetableProvider),
    loading: (_) => const AppSkeleton(height: 240, radius: AppRadii.lg),
    onRetry: () => reloadTimetable(ref),
    data: (context, plan) => plan.courses.isEmpty
        ? const Appear(
            child: AppText(
              'Nessun esame del piano ancora da sostenere ha un orario '
              'pubblicato quest\'anno.',
              tone: AppTextTone.muted,
            ),
          )
        : Appear(
            child: AppTileGroup(
              label: 'Dal piano di studi',
              description:
                  'Gli esami ancora da sostenere. Se un corso ha più edizioni, '
                  'tieni solo la tua.',
              children: [
                for (final course in plan.courses)
                  AppTile(
                    leading: _icon(context, course.name, course.code),
                    title: courseTitle(course.name),
                    subtitle: _details(course),
                    showChevron: false,
                    onPress: () => _toggle(ref, course),
                    trailing: AppSwitch(
                      value: !selection.hidden.contains(course.id),
                      semanticLabel: 'Mostra ${courseTitle(course.name)}',
                      onChange: (_) => _toggle(ref, course),
                    ),
                  ),
              ],
            ),
          ),
  );

  List<Widget> _unmatched(BuildContext context, WidgetRef ref) {
    final exams = ref.watch(planTimetableProvider).value?.unmatched ?? const [];
    return [
      if (exams.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xl),
        Appear(
          key: const ValueKey('unmatched'),
          index: 2,
          child: AppTileGroup(
            label: 'Senza orario',
            description:
                'Esami del piano senza lezioni pubblicate quest\'anno. Se li '
                'segui, cercali per nome e aggiungili.',
            children: [
              for (final exam in exams)
                AppTile(
                  leading: _icon(context, exam.name, exam.code),
                  title: courseTitle(exam.name),
                  subtitle: exam.code,
                ),
            ],
          ),
        ),
      ],
    ];
  }

  void _toggle(WidgetRef ref, TimetableCourse course) => ref
      .read(timetableCoursesProvider.notifier)
      .setVisible(course, selection.hidden.contains(course.id));
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({
    required this.query,
    required this.selection,
    required this.maxResults,
  });

  final String query;
  final TimetableSelection selection;
  final int maxResults;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planTimetableProvider).value;
    return AsyncValueView(
      value: ref.watch(timetableCatalogProvider),
      loading: (_) => const AppSkeleton(height: 240, radius: AppRadii.lg),
      onRetry: () => ref.read(timetableCatalogProvider.notifier).reload(),
      data: (context, catalog) {
        final results = searchCourses(
          catalog,
          query,
        ).take(maxResults + 1).toList();
        if (results.isEmpty) {
          return const EmptyState(
            title: 'Nessun corso trovato',
            message: 'Prova con un\'altra parola del nome o con il docente.',
          );
        }
        final shown = results.take(maxResults).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTileGroup(
              label: 'Risultati',
              description: results.length > maxResults
                  ? 'Solo i primi $maxResults: scrivi di più per restringere.'
                  : null,
              children: [
                for (final course in shown)
                  _resultTile(context, ref, course, plan),
              ],
            ),
          ],
        );
      },
    );
  }

  AppTile _resultTile(
    BuildContext context,
    WidgetRef ref,
    TimetableCourse course,
    PlanTimetable? plan,
  ) {
    final inPlan = plan?.courses.contains(course) ?? false;
    final added = selection.extra.contains(course);
    final notifier = ref.read(timetableCoursesProvider.notifier);
    final name = courseTitle(course.name);
    return AppTile(
      leading: _icon(context, course.name, course.code),
      title: name,
      subtitle: [
        _details(course),
        if (inPlan) 'Nel piano di studi',
        if (added) 'Aggiunto: tocca per togliere',
      ].where((s) => s.isNotEmpty).join(' · '),
      showChevron: false,
      onPress: inPlan
          ? null
          : () => added ? notifier.remove(course) : notifier.add(course),
      trailing: inPlan
          ? null
          : AppIcon(
              added ? AppIcons.added : AppIcons.add,
              color: added
                  ? context.colors.success
                  : context.colors.primaryText,
            ),
    );
  }
}

/// The courses of [catalog] whose name, teacher or code contain every word
/// of [query], ignoring case and accents.
Iterable<TimetableCourse> searchCourses(
  List<TimetableCourse> catalog,
  String query,
) {
  final words = normalizeName(query).split(' ').where((w) => w.isNotEmpty);
  if (words.isEmpty) return const [];
  return catalog.where((course) {
    final text = normalizeName(
      '${course.name} ${course.teacher} ${course.code} ${course.id}',
    );
    return words.every(text.contains);
  });
}
