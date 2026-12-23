import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/features/timetable/course_icon.dart';
import 'package:open_statale/features/timetable/timetable_format.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/timetable.dart';

/// The exams still to take, from the exam registration service: those of
/// the study plan by how soon their sessions are, then the others of the
/// degree course, closed. Searchable by name or code. A section of Home.
class PlanExamsSection extends ConsumerStatefulWidget {
  const PlanExamsSection({
    super.key,
    required this.bookings,
    required this.now,
  });

  /// The sessions the student has registered for.
  final List<ExamBooking> bookings;
  final DateTime now;

  @override
  ConsumerState<PlanExamsSection> createState() => _PlanExamsSectionState();
}

class _PlanExamsSectionState extends ConsumerState<PlanExamsSection> {
  final _search = TextEditingController();
  bool _othersOpen = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AsyncValueView(
    value: ref.watch(planExamsProvider),
    loading: (_) => const ListSkeleton(padding: EdgeInsets.zero),
    onRetry: () => ref.invalidate(planExamsProvider),
    data: _content,
  );

  Widget _content(BuildContext context, List<PlanExam> exams) {
    // Apart, so that the plan shows even when these can't be loaded.
    final degree = ref.watch(degreeExamsProvider);
    final others = degree.value?.others ?? const <PlanExam>[];
    if (exams.isEmpty && others.isEmpty && degree.hasValue) {
      return const EmptyState(
        title: 'Nessun esame da sostenere',
        message: 'Non ci sono esami del corso di laurea ancora da sostenere.',
      );
    }

    final words = normalizeName(_search.text)
        .split(' ')
        .where((w) => w.isNotEmpty);
    final sections = words.isEmpty
        ? _all(exams, others)
        : _results(words, exams, others, searching: degree.isLoading);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Cerca un esame',
          hint: 'Nome o codice',
          controller: _search,
          textInputAction: TextInputAction.search,
        ),
        for (final section in [
          ...sections,
          if (degree.isLoading && !degree.hasValue)
            const AppSkeleton(height: 56, radius: AppRadii.lg)
          else if (degree.hasError && !degree.hasValue)
            AppButton(
              label: 'Altri esami non disponibili, riprova',
              icon: AppIcons.refresh,
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
              onPress: () => ref.invalidate(degreeExamsProvider),
            ),
        ]) ...[const SizedBox(height: AppSpacing.xl), section],
      ],
    );
  }

  List<Widget> _all(List<PlanExam> exams, List<PlanExam> others) {
    final open = <PlanExam>[];
    final upcoming = <PlanExam>[];
    final none = <PlanExam>[];
    for (final exam in exams) {
      (exam.canRegister
              ? open
              : _dayOf(exam) != null
              ? upcoming
              : none)
          .add(exam);
    }
    upcoming.sort((a, b) => _dayOf(a)!.compareTo(_dayOf(b)!));
    return [
      if (exams.isEmpty)
        const AppText(
          'Nel tuo piano di studi non ci sono esami da sostenere.',
          tone: AppTextTone.muted,
        ),
      for (final (label, list) in [
        ('Iscrizioni aperte', open),
        ('Prossimi appelli', upcoming),
        ('Senza appelli', none),
      ])
        if (list.isNotEmpty)
          AppTileGroup(
            label: label,
            children: [for (final exam in list) _planTile(exam)],
          ),
      if (others.isNotEmpty)
        AppTileGroup(
          description: 'Fuori dal tuo piano di studi.',
          children: [
            AppTile(
              title: 'Altri esami del corso (${others.length})',
              expanded: _othersOpen,
              onPress: () => setState(() => _othersOpen = !_othersOpen),
            ),
            if (_othersOpen)
              for (final exam in others) _otherTile(exam),
          ],
        ),
    ];
  }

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
          label: 'Altri esami del corso (${outside.length})',
          children: [for (final exam in outside) _otherTile(exam)],
        ),
    ];
  }

  /// The registration of the student for [exam], unless it is over.
  ExamBooking? _bookingOf(PlanExam exam) {
    final name = normalizeName(exam.name);
    final now = widget.now;
    final today = DateTime(now.year, now.month, now.day);
    return widget.bookings
        .where(
          (b) =>
              normalizeName(b.course) == name &&
              !(b.day?.isBefore(today) ?? false),
        )
        .firstOrNull;
  }

  /// The day of the session the student has registered for, else of the next
  /// one. Null without sessions; far away when the day can't be read.
  DateTime? _dayOf(PlanExam exam) {
    final booking = _bookingOf(exam);
    final next = exam.nextSession(today: widget.now);
    if (booking == null && next == null) return null;
    return booking?.day ?? next?.day ?? DateTime(9999);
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
    final booking = _bookingOf(exam);
    final date = booking?.date ?? '';
    // The session booked, which may not be the next one.
    final session = date.isEmpty
        ? exam.nextSession(today: widget.now)
        : exam.sessions.where((s) => s.date == date).firstOrNull;
    final when = date.isEmpty ? session?.date ?? '' : date;
    final kind = session?.kind ?? '';
    final (status, tint) = booking != null
        ? ('Iscritto', colors.violet)
        : exam.canRegister
        ? ('Aperte', colors.mint)
        : ('', colors.mint);
    // Beside large text the badge would leave no room for the name.
    final badge = status.isNotEmpty && !context.largeText;
    return AppTile(
      leading: _icon(exam),
      title: courseTitle(exam.name),
      subtitle: when.isEmpty && booking == null
          ? 'Nessun appello disponibile'
          : [
              if (!badge && status.isNotEmpty) status,
              if (when.isNotEmpty) when,
              if (kind.isNotEmpty) sentenceCase(kind),
              if (exam.sessions.length > 1) '${exam.sessions.length} appelli',
              if (when.isEmpty) exam.code,
            ].join(' · '),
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
