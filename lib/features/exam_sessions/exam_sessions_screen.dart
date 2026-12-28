import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/course_look.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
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
    if (mounted) await _refresh(provider);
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

    return AppScaffold(
      header: const AppDetailHeader(title: 'Appelli'),
      body: AppRefresh(
        onRefresh: () => _refresh(provider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: listPagePadding,
          children: [
            Appear(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText.caption(
                    [
                      if (exam.credits.isNotEmpty) '${exam.credits} CFU',
                      exam.code,
                    ].join(' · '),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppText.headline(courseTitle(exam.name)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Appear(
              child: AppTileGroup(
                children: [
                  AppTile(
                    leading: AppIcon(
                      AppIcons.courseInfo,
                      color: context.colors.primaryText,
                    ),
                    title: 'Informazioni sul corso',
                    subtitle: 'Programma, docenti, MyAriel e gruppo Telegram',
                    onPress: () => Navigator.of(context).pushNamed(
                      '/course-info',
                      arguments: CourseInfoArgs(
                        CourseRef(
                          name: exam.name,
                          code: exam.code,
                          teacher: exam
                              .withSessions(sessions)
                              .presidents
                              .join(', '),
                        ),
                        look: args.look,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (value.isLoading && sessions.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  children: [
                    AppSpinner(size: AppSpinnerSize.sm),
                    SizedBox(width: AppSpacing.sm),
                    AppText(
                      'Carico gli appelli…',
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                    ),
                  ],
                ),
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
                index: i + 1,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _SessionCard(
                    session: session,
                    loading: value.isLoading && !session.hasDetail,
                  ),
                ),
              ),
            if (sessions.any((s) => s.canRegister)) ...[
              const SizedBox(height: AppSpacing.md),
              Appear(
                key: const ValueKey('register'),
                index: sessions.length + 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppButton(
                      label: 'Iscriviti sul sito',
                      icon: AppIcons.link,
                      variant: AppButtonVariant.outline,
                      onPress: () => _openSite(provider),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const AppText(
                      "L'iscrizione si conferma sul sito dell'Ateneo, che si apre "
                      "nell'app.",
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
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
  const _SessionCard({required this.session, required this.loading});

  final ExamSession session;

  /// Its time, place and registration window are on their way.
  final bool loading;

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
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppText(
                    session.date,
                    variant: AppTextVariant.title,
                    color: open ? colors.mint.foreground : null,
                  ),
                ),
                if (countdown.isNotEmpty)
                  AppBadge(
                    label: countdown,
                    tint: open ? colors.mint : colors.violet,
                  ),
              ],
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
    );
  }
}
