import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_alerts_controller.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/features/exam_sessions/exam_reminders.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/services/exam_notifier.dart';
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

  /// Where the session of the last bell lit will be.
  AppToastMessage? _toast;

  Future<void> _refresh(ExamSessionsProvider provider) async {
    setState(() => _refreshed = true);
    try {
      ref.invalidate(provider);
      await ref.read(provider.future);
    } catch (_) {
      // The page says it.
    }
  }

  Future<void> _setAlert(
    PlanExam exam,
    ExamSession session, {
    required bool on,
    required bool outsidePlan,
  }) async {
    final alert = (code: exam.code, date: session.date);
    final alerts = ref.read(examAlertsProvider.notifier);
    if (!on) {
      setState(() => _toast = null);
      return alerts.remove(alert);
    }
    final notifier = ref.read(examNotifierProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    await alerts.add(
      alert,
      alertDetailOf(exam, session, outsidePlan: outsidePlan),
    );
    var allowed = false;
    try {
      allowed = await notifier.askPermission();
    } catch (error, stack) {
      noteNotifierError(error, stack);
    }
    // Nothing was set before the permission.
    if (allowed) container.invalidate(examRemindersProvider);
    if (!mounted) return;
    // Put out while the question was there.
    final detail = ref.read(examAlertsProvider).value?[alert];
    if (detail == null) return;
    setState(
      () => _toast = AppToastMessage(
        alertToast(
          detail,
          open: session.canRegister,
          allowed: allowed,
          now: DateTime.now(),
        ),
        icon: AppIcons.alertActive,
        // It has more to say.
        duration: outsidePlan ? const Duration(seconds: 6) : AppToast.duration,
      ),
    );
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
    final given = whole && !_refreshed && !kept;
    final value = given ? AsyncData(exam.sessions) : ref.watch(provider);
    final loaded = value.value ?? const <ExamSession>[];
    final sessions = loaded.isNotEmpty ? loaded : exam.sessions;

    // The list of the plan has the days of the first session only.
    if (!given) {
      ref.listen(provider, (_, next) {
        if (next.value case final sessions?) {
          ref.read(examAlertsProvider.notifier).learn([
            exam.withSessions(sessions),
          ]);
        }
      });
    }

    final look = args.look ?? CourseLook.row(context, exam.name, exam.code);
    final alerts = ref.watch(examAlertsProvider).value ?? const {};
    final bookings =
        ref.watch(studentControllerProvider).value?.bookings ?? const [];
    // Null until the plan is there: the bells of the others work differently.
    final inPlan = ref
        .watch(planExamsProvider)
        .value
        ?.any((e) => e.code == exam.code);

    final canRegister = sessions.any((s) => s.canRegister);
    return AppScaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          SubjectPage(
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
                        canAlert:
                            inPlan != null &&
                            !isBookedFor(exam, session, bookings),
                        outsidePlan: inPlan == false,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: AppSpacing.page,
            right: AppSpacing.page,
            bottom: AppSpacing.md,
            child: SafeArea(
              top: false,
              // The footer has its own.
              bottom: !canRegister,
              child: AppToast(
                message: _toast,
                onDone: () => setState(() => _toast = null),
              ),
            ),
          ),
        ],
      ),
      footer: canRegister
          ? _RegisterFooter(onPress: () => _openSite(provider))
          : null,
    );
  }

  Widget _card(
    PlanExam exam,
    ExamSession session, {
    required bool loading,
    required ExamAlertDetails alerts,
    required bool canAlert,
    required bool outsidePlan,
  }) {
    final alert = (code: exam.code, date: session.date);
    // Whether it may still open is said by its details.
    // Outside the plan Home only has the days saved: no bell without them,
    // unless it is to be put out.
    final shown =
        canAlert &&
        (session.canRegister || !loading && session.mayOpen()) &&
        (!outsidePlan ||
            alerts.containsKey(alert) ||
            session.opensDay != null && session.closesDay != null);
    return _SessionCard(
      session: session,
      loading: loading,
      alert: shown ? alerts.containsKey(alert) : null,
      onAlert: (on) =>
          _setAlert(exam, session, on: on, outsidePlan: outsidePlan),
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
            const AppText.caption(
              "L'iscrizione si conferma sul sito dell'Ateneo",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Iscriviti sul sito',
              icon: AppIcons.link,
              onPress: onPress,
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

  /// Whether Home shows it while registration is open, null when it can't.
  final bool? alert;
  final ValueChanged<bool> onAlert;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final open = session.canRegister;
    final details = [
      if (session.kind.isNotEmpty) sentenceCase(session.kind),
      if (session.time.isNotEmpty) 'ore ${session.time}',
      if (session.place.isNotEmpty) placeName(session.place),
    ];
    final status = registrationStatus(session);

    return AppCard(
      tint: open ? colors.mint : null,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    // The bell is beside it.
                    padding: const EdgeInsets.only(right: _Bell.size),
                    child: AppText(
                      session.date,
                      variant: AppTextVariant.title,
                      color: open ? colors.mint.foreground : null,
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
          ),
          Positioned(
            top: AppSpacing.sm,
            right: AppSpacing.xs,
            // It comes with the details, when the card is already on screen.
            child: AnimatedSwitcher(
              duration: AppMotion.reduced(context)
                  ? Duration.zero
                  : AppMotion.medium,
              child: switch (alert) {
                final on? => _Bell(session: session, on: on, onChange: onAlert),
                null => const SizedBox.shrink(),
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Filled while Home shows the session, or will once registration opens.
class _Bell extends StatelessWidget {
  const _Bell({
    required this.session,
    required this.on,
    required this.onChange,
  });

  static const size = AppSpacing.touchTarget;

  final ExamSession session;
  final bool on;
  final ValueChanged<bool> onChange;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Semantics(
        toggled: on,
        child: AppPressable(
          semanticLabel: alertLabel(session),
          scale: 0.85,
          onPress: () => onChange(!on),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: AppIcon(
                on ? AppIcons.alertActive : AppIcons.alert,
                color: session.canRegister
                    ? colors.mint.foreground
                    : colors.primaryText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
