import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/timetable.dart';

/// The argument of `/other-exams`.
class OtherExamsArgs {
  const OtherExamsArgs({required this.bookings, required this.now});

  /// The sessions the student has registered for.
  final List<ExamBooking> bookings;
  final DateTime now;
}

/// The exams without a place on the line of `ExamsSection`: those of the study
/// plan without sessions and the others of the degree course. The search, by
/// name or code, finds every exam still to take. Opened with [OtherExamsArgs]
/// as route argument.
class OtherExamsScreen extends ConsumerStatefulWidget {
  const OtherExamsScreen({super.key});

  @override
  ConsumerState<OtherExamsScreen> createState() => _OtherExamsScreenState();
}

class _OtherExamsScreenState extends ConsumerState<OtherExamsScreen> {
  String _search = '';

  OtherExamsArgs get _args =>
      ModalRoute.of(context)!.settings.arguments! as OtherExamsArgs;

  @override
  Widget build(BuildContext context) {
    // Apart, so that each shows even when the other can't be loaded.
    final plan = ref.watch(planExamsProvider);
    final degree = ref.watch(degreeExamsProvider);
    final exams = plan.value ?? const <PlanExam>[];
    final others = degree.value?.others ?? const <PlanExam>[];
    final loading =
        (plan.isLoading && !plan.hasValue) ||
        (degree.isLoading && !degree.hasValue);

    final words = normalizeName(_search).split(' ').where((w) => w.isNotEmpty);
    final sections = [
      ...words.isEmpty
          ? _all(exams, others)
          : _results(words, exams, others, searching: loading),
      if (loading)
        const AppSkeleton(height: 56, radius: AppRadii.lg)
      else ...[
        if (plan.hasError && !plan.hasValue)
          _retry(
            'Esami del piano non disponibili, riprova',
            () => ref.invalidate(planExamsProvider),
          ),
        if (degree.hasError && !degree.hasValue)
          _retry(
            'Altri esami non disponibili, riprova',
            () => ref.invalidate(degreeExamsProvider),
          ),
      ],
    ];
    return AppScaffold(
      body: BandDetailPage(
        color: context.colors.hero,
        title: 'Altri esami',
        onRefresh: _refresh,
        children: [
          AppSearchField(
            label: 'Cerca un esame',
            showLabel: false,
            hint: 'Cerca per nome o codice',
            onChange: (text) => setState(() => _search = text),
          ),
          if (sections.isEmpty)
            const EmptyState(
              title: 'Nessun altro esame',
              message: 'Gli esami ancora da sostenere hanno tutti un appello.',
            ),
          ...sections,
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(planExamsProvider)
      ..invalidate(degreeExamsProvider);
    await ref.read(planExamsProvider.future);
    await ref.read(degreeExamsProvider.future);
  }

  Widget _retry(String label, VoidCallback onPress) => AppButton(
    label: label,
    icon: AppIcons.refresh,
    variant: AppButtonVariant.ghost,
    size: AppButtonSize.sm,
    onPress: onPress,
  );

  List<Widget> _all(List<PlanExam> exams, List<PlanExam> others) => [
    if (exams.where((e) => e.sessions.isEmpty).toList() case final none
        when none.isNotEmpty)
      AppTileGroup(
        label: 'Senza appelli',
        children: [for (final exam in none) _planTile(exam)],
      ),
    if (others.isNotEmpty)
      AppTileGroup(
        label: 'Fuori dal tuo piano',
        children: [for (final exam in others) _otherTile(exam)],
      ),
  ];

  /// [searching] when the other exams are still to come.
  List<Widget> _results(
    Iterable<String> words,
    List<PlanExam> exams,
    List<PlanExam> others, {
    required bool searching,
  }) {
    List<PlanExam> matching(List<PlanExam> list) => [
      for (final exam in list)
        if (normalizeName('${exam.name} ${exam.code}') case final text
            when words.every(text.contains))
          exam,
    ];
    final inPlan = matching(exams);
    final outside = matching(others);
    return [
      if (inPlan.isEmpty && outside.isEmpty && !searching)
        const EmptyState(
          title: 'Nessun esame trovato',
          message: 'Prova con un\'altra parola del nome o con il codice.',
        ),
      if (inPlan.isNotEmpty)
        AppTileGroup(
          label: 'Nel tuo piano di studi (${inPlan.length})',
          children: [for (final exam in inPlan) _planTile(exam)],
        ),
      if (outside.isNotEmpty)
        AppTileGroup(
          label: 'Fuori dal tuo piano (${outside.length})',
          children: [for (final exam in outside) _otherTile(exam)],
        ),
    ];
  }

  void _open(PlanExam exam) => Navigator.of(context).pushNamed(
    '/exam-sessions',
    arguments: ExamSessionsArgs(
      exam,
      look: CourseLook.row(context, exam.name, exam.code),
    ),
  );

  Widget _icon(PlanExam exam) => AppDuotoneTile(
    courseIcon(exam.name),
    tint: courseTint(context, exam.code),
  );

  AppTile _planTile(PlanExam exam) {
    final colors = context.colors;
    final step = examsToCome(
      [exam],
      _args.bookings,
      now: _args.now,
    ).where((s) => s.exam != null).firstOrNull;
    final (status, tint) = step?.booking != null
        ? ('Iscritto', colors.violet)
        : exam.canRegister
        ? ('Aperte', colors.mint)
        : ('', colors.mint);
    // Beside large text the badge would leave no room for the name.
    final badge = status.isNotEmpty && !context.largeText;
    return AppTile(
      leading: _icon(exam),
      title: courseTitle(exam.name),
      subtitle: step == null
          ? 'Nessun appello disponibile'
          : [
              if (!badge && status.isNotEmpty) status,
              ...toComeLines(step, now: _args.now),
            ].join('\n'),
      trailing: badge ? AppBadge(label: status, tint: tint) : null,
      onPress: exam.sessions.isEmpty ? null : () => _open(exam),
    );
  }

  /// The sessions of these exams are only known once opened.
  AppTile _otherTile(PlanExam exam) => AppTile(
    leading: _icon(exam),
    title: courseTitle(exam.name),
    subtitle: [
      if (exam.credits.isNotEmpty) '${exam.credits} CFU',
      exam.code,
    ].join(' · '),
    onPress: () => _open(exam),
  );
}
