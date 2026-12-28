import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_alerts_controller.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

/// The sessions of an exam with registration window, time and place.
/// Opened with [ExamSessionsArgs] as route argument: its sessions are shown
/// right away. Only the details they lack are loaded, each in its card.
class ExamSessionsScreen extends ConsumerStatefulWidget {
  const ExamSessionsScreen({super.key});

  @override
  ConsumerState<ExamSessionsScreen> createState() => _ExamSessionsScreenState();
}

class _ExamSessionsScreenState extends ConsumerState<ExamSessionsScreen> {
  /// Asked for by the student, even if nothing was missing.
  bool _refreshed = false;

  /// The alerts switched here: an open session keeps its switch until the page
  /// is left, to think again.
  final _switched = <ExamAlert>{};

  Future<void> _refresh(ExamSessionsProvider provider) async {
    setState(() => _refreshed = true);
    try {
      ref.invalidate(provider);
      await ref.read(provider.future);
    } catch (_) {
      // The page says it.
    }
  }

  /// The student may have registered there.
  Future<void> _openSite(ExamSessionsProvider provider) async {
    await ref
        .read(unimiWebOpenerProvider)
        .open(context, UnimiWebPage.examRegistration);
    if (!mounted) return;
    // From unimia, which says who has registered.
    await Future.wait([_refresh(provider), refreshStudent(ref)]);
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments! as ExamSessionsArgs;
    final exam = args.exam;
    final provider = examSessionsProvider(exam.code);
    final whole =
        exam.sessions.isNotEmpty && exam.sessions.every((s) => s.hasDetail);
    // What was loaded before is at least as recent as what the page is given.
    // As in course_info_controller: Riverpod 3.5 has no replacement yet.
    // ignore: deprecated_member_use
    final kept = ref.exists(provider);
    final value = whole && !_refreshed && !kept
        ? AsyncData(exam.sessions)
        : ref.watch(provider);
    final loaded = value.value ?? const <ExamSession>[];
    final sessions = loaded.isNotEmpty ? loaded : exam.sessions;

    final look = args.look ?? CourseLook.row(context, exam.name, exam.code);
    final alerts = ref.watch(examAlertsProvider).value ?? const <ExamAlert>{};
    final bookings =
        ref.watch(studentControllerProvider).value?.bookings ?? const [];
    // Home looks at the exams of the plan only: no promises for the others.
    final inPlan =
        ref.watch(planExamsProvider).value?.any((e) => e.code == exam.code) ??
        false;

    return AppScaffold(
      body: SubjectPage(
        barTitle: 'Appelli',
        title: courseTitle(exam.name),
        tint: look.tintOf(context),
        icon: look.icon,
        subtitle: [
          if (exam.credits.isNotEmpty) '${exam.credits} CFU',
          exam.code,
        ].join(' · '),
        scrolledNote: 'Appelli',
        action: BandAction(
          icon: AppIcons.courseInfo,
          label: 'Info corso',
          onPress: () => Navigator.of(context).pushNamed(
            '/course-info',
            arguments: CourseInfoArgs(
              CourseRef(
                name: exam.name,
                code: exam.code,
                teacher: exam.withSessions(sessions).presidents.join(', '),
              ),
              look: look,
            ),
          ),
        ),
        onRefresh: () => _refresh(provider),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (value.isLoading && sessions.isEmpty)
              const Row(
                children: [
                  AppSpinner(size: AppSpinnerSize.sm),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppText(
                      'Carico gli appelli…',
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                    ),
                  ),
                ],
              )
            else if (value.hasError && !value.isLoading)
              Appear(
                key: const ValueKey('retry'),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: AppButton(
                    label: 'Dettagli non disponibili, riprova',
                    icon: AppIcons.refresh,
                    variant: AppButtonVariant.ghost,
                    size: AppButtonSize.sm,
                    onPress: () => ref.invalidate(provider),
                  ),
                ),
              ),
            if (sessions.isEmpty && value.hasValue)
              const Appear(
                key: ValueKey('none'),
                child: AppText(
                  'Nessun appello disponibile.',
                  tone: AppTextTone.muted,
                ),
              ),
            for (final (i, session) in sessions.indexed)
              Appear(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _card(
                    exam,
                    session,
                    loading: value.isLoading && !session.hasDetail,
                    alerts: alerts,
                    canAlert: inPlan && !isBookedFor(exam, session, bookings),
                  ),
                ),
              ),
          ],
        ),
      ),
      footer: sessions.any((s) => s.canRegister)
          ? _RegisterFooter(onPress: () => _openSite(provider))
          : null,
    );
  }

  Widget _card(
    PlanExam exam,
    ExamSession session, {
    required bool loading,
    required Set<ExamAlert> alerts,
    required bool canAlert,
  }) {
    final alert = (code: exam.code, date: session.date);
    final on = alerts.contains(alert);
    final shown =
        canAlert &&
        !loading &&
        (session.mayOpen() ||
            session.canRegister && (on || _switched.contains(alert)));
    return _SessionCard(
      session: session,
      loading: loading,
      alert: shown ? on : null,
      onAlert: (on) {
        _switched.add(alert);
        ref.read(examAlertsProvider.notifier).set(alert, on: on);
      },
    );
  }
}

/// The way to the site to register, always at hand.
class _RegisterFooter extends StatelessWidget {
  const _RegisterFooter({required this.onPress});

  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.background,
      border: Border(top: BorderSide(color: context.colors.border)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.sm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              label: 'Iscriviti sul sito',
              icon: AppIcons.link,
              onPress: onPress,
            ),
            const SizedBox(height: AppSpacing.sm),
            const AppText.caption(
              "L'iscrizione si conferma sul sito dell'Ateneo",
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Where registration for [session] stands, "" if its details aren't loaded.
String registrationStatus(ExamSession session, {DateTime? today}) {
  final now = today ?? DateTime.now();
  final opens = session.opensDay;
  final window = session.closesOn.isEmpty ? '' : ' al ${session.closesOn}';
  if (session.canRegister) {
    return session.closesOn.isEmpty
        ? 'Iscrizioni aperte'
        : 'Iscrizioni aperte fino al ${session.closesOn}';
  }
  if (opens != null && opens.isAfter(DateTime(now.year, now.month, now.day))) {
    return 'Iscrizioni dal ${session.opensOn}$window';
  }
  if (session.closedReason.isNotEmpty) return session.closedReason;
  if (session.closesOn.isNotEmpty) {
    return 'Iscrizioni chiuse il ${session.closesOn}';
  }
  return '';
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.session,
    required this.loading,
    required this.alert,
    required this.onAlert,
  });

  final ExamSession session;

  /// Its time, place and registration window are on their way.
  final bool loading;

  /// Whether the student wants to be told when registration opens, null when
  /// there is nothing to be told.
  final bool? alert;
  final ValueChanged<bool> onAlert;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final open = session.canRegister;
    final countdown = switch (session.day) {
      final day? => daysUntil(day),
      null => '',
    };
    final details = [
      if (session.kind.isNotEmpty) sentenceCase(session.kind),
      if (session.time.isNotEmpty) 'ore ${session.time}',
      if (session.place.isNotEmpty) placeName(session.place),
    ];
    final status = registrationStatus(session);

    return AppCard(
      tint: open ? colors.mint : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  // On two lines when the text is large.
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.md,
                    children: [
                      AppText(
                        session.date,
                        variant: AppTextVariant.title,
                        color: open ? colors.mint.foreground : null,
                      ),
                      if (countdown.isNotEmpty)
                        AppBadge(
                          label: countdown,
                          tint: open ? colors.mint : colors.violet,
                        ),
                    ],
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  AppText(details.join(' · ')),
                ],
                if (session.president.isNotEmpty)
                  AppText(
                    'Presidente: ${personName(session.president)}',
                    variant: AppTextVariant.bodySmall,
                    tone: AppTextTone.muted,
                  ),
                if (loading) ...[
                  const SizedBox(height: AppSpacing.sm),
                  // As tall as the line that takes its place.
                  Semantics(
                    label: 'Carico i dettagli',
                    child: const AppSkeleton(width: 180, height: 20),
                  ),
                ] else if (status.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppText(
                    status,
                    variant: open
                        ? AppTextVariant.bodyStrong
                        : AppTextVariant.bodySmall,
                    color: open ? colors.mint.foreground : null,
                    tone: open ? null : AppTextTone.muted,
                  ),
                ],
              ],
            ),
          ),
          // It comes with the details, when the card is already on screen.
          AnimatedSwitcher(
            duration: AppMotion.reduced(context)
                ? Duration.zero
                : AppMotion.medium,
            reverseDuration: AppMotion.reduced(context)
                ? Duration.zero
                : AppMotion.fast,
            switchInCurve: AppMotion.enter,
            switchOutCurve: AppMotion.exit,
            transitionBuilder: (child, animation) => SizeTransition(
              sizeFactor: animation,
              alignment: Alignment.topCenter,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: switch (alert) {
              final on? => _AlertRow(
                session: session,
                on: on,
                onChange: onAlert,
              ),
              null => const SizedBox(width: double.infinity),
            },
          ),
        ],
      ),
    );
  }
}

/// "Avvisami quando aprono" with its switch, below a line. The whole row
/// toggles.
class _AlertRow extends StatelessWidget {
  const _AlertRow({
    required this.session,
    required this.on,
    required this.onChange,
  });

  final ExamSession session;
  final bool on;
  final ValueChanged<bool> onChange;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final open = session.canRegister;
    final label = alertLabel(session, on: on);
    final color = open
        ? colors.mint.foreground
        : on
        ? colors.primaryText
        : null;
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: open
                ? colors.mint.foreground.withValues(alpha: 0.2)
                : colors.border,
          ),
        ),
      ),
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: MergeSemantics(
        child: Semantics(
          toggled: on,
          child: AppPressable(
            onPress: () => onChange(!on),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.touchTarget,
              ),
              child: Row(
                children: [
                  AppIcon(
                    AppIcons.notice,
                    size: 20,
                    color: color ?? colors.mutedForeground,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppText(
                      label,
                      variant: on
                          ? AppTextVariant.bodyStrong
                          : AppTextVariant.body,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  ExcludeSemantics(
                    child: IgnorePointer(
                      child: AppSwitch(
                        value: on,
                        semanticLabel: label,
                        onChange: (_) {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
