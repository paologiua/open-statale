import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/diagnostics/issue_report.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/features/shared/open_link.dart';
import 'package:open_statale/services/issue_reporter.dart';

/// Opens the report of [error], from an [ErrorState]: with the event the
/// app recorded for it, if any.
void openReport(BuildContext context, Object? error) =>
    Navigator.of(context)
        .pushNamed('/report', arguments: DiagnosticsLog.shared.eventFor(error));

/// Reports a problem to the developers, as an issue on GitHub. Opened with
/// the [DiagnosticEvent] it starts from as route argument, or none from the
/// profile. Nothing is sent before the user sees it and taps "Invia".
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, this.log});

  /// The log the recent events come from: the app's own unless given.
  final DiagnosticsLog? log;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _description = TextEditingController();
  final _form = GlobalKey<FormState>();
  var _technical = true;
  var _sending = false;
  String? _failure;
  SentReport? _sent;

  DiagnosticsLog get _log => widget.log ?? DiagnosticsLog.shared;

  /// The events as the screen opened: what the preview shows is what is
  /// sent, even if more go wrong meanwhile.
  late final List<DiagnosticEvent> _events = _log.events;
  late final List<String> _personal = _log.personal;

  DiagnosticEvent? get _event =>
      ModalRoute.of(context)?.settings.arguments as DiagnosticEvent?;

  @override
  void initState() {
    super.initState();
    // The preview follows what is typed.
    _description.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  IssueReport _report(AppInfo app) => composeReport(
    description: _description.text,
    app: app,
    event: _event,
    recent: _events,
    technical: _technical,
    personal: _personal,
  );

  Future<void> _send(AppInfo app) async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      final sent = await ref.read(issueReporterProvider).send(_report(app));
      if (mounted) setState(() => _sent = sent);
    } on ReportFailedException catch (e) {
      if (mounted) setState(() => _failure = e.message);
    } catch (_) {
      // Never a tap that does nothing.
      if (mounted) {
        setState(
          () => _failure =
              'Non riesco a inviare la segnalazione. Riprova più tardi.',
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sent = _sent;
    final app =
        ref.watch(currentAppInfoProvider).value ??
        const AppInfo(version: '?', system: '?');
    return AppScaffold(
      header: const AppDetailHeader(title: 'Segnala un problema'),
      body: sent != null ? _Sent(sent: sent) : _formView(context, app),
    );
  }

  Widget _formView(BuildContext context, AppInfo app) {
    final event = _event;
    final hasDetails = event != null || _events.isNotEmpty;
    final report = _report(app);
    final intro = event != null
        ? 'Qualcosa non ha funzionato. Raccontaci cosa stavi facendo: ci '
              'aiuta a capire il problema e a risolverlo.'
        : 'Qualcosa non funziona come dovrebbe? Descrivi cosa è successo e '
              'cosa ti aspettavi.';
    final sections = <Widget>[
      // Said before typing, not only next to the button.
      AppText(
        intro,
        tone: AppTextTone.muted,
        emphasis: 'Non scrivere dati personali, come nome, matricola o email.',
      ),
      Form(
        key: _form,
        child: AppTextField(
          controller: _description,
          label: 'Cosa è successo?',
          hint: 'Es. aprendo Esami, la lista è vuota',
          minLines: 4,
          maxLines: 8,
          maxLength: maxDescriptionLength,
          // An error already says something; by hand, the words are all.
          validator: (text) => event == null && (text ?? '').trim().isEmpty
              ? 'Scrivi cosa è successo'
              : null,
        ),
      ),
      if (hasDetails)
        AppTileGroup(
          children: [
            AppTile(
              title: 'Allega i dettagli tecnici',
              subtitle: 'L\'errore e gli ultimi eventi, senza dati personali',
              trailing: IgnorePointer(
                child: AppSwitch(
                  value: _technical,
                  semanticLabel: 'Allega i dettagli tecnici',
                  onChange: (_) {},
                ),
              ),
              onPress: () => setState(() => _technical = !_technical),
            ),
          ],
        ),
      // Open: nothing goes without being shown.
      ExpandableSection(
        title: 'Cosa verrà inviato',
        initiallyOpen: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppText.caption('Titolo'),
            const SizedBox(height: AppSpacing.xs),
            AppText(
              '$issueTitlePrefix${report.title}',
              variant: AppTextVariant.bodyStrong,
            ),
            const SizedBox(height: AppSpacing.md),
            const AppText.caption('Testo'),
            const SizedBox(height: AppSpacing.xs),
            AppText(report.body.trimRight(), variant: AppTextVariant.bodySmall),
          ],
        ),
      ),
    ];
    // Always in reach, above the keyboard too, with the warning right above
    // it: the receipt's button sits there the same way.
    final footer = SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.page,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_failure case final failure?) ...[
              AppText(failure, tone: AppTextTone.destructive),
              const SizedBox(height: AppSpacing.sm),
            ],
            const AppText.caption(
              'La segnalazione sarà pubblica su GitHub. Controlla che il testo '
              'non contenga dati personali.',
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Invia',
              icon: AppIcons.report,
              loading: _sending,
              onPress: _sending ? null : () => _send(app),
            ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: listPagePadding,
            children: [
              for (final (i, section) in sections.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.lg),
                Appear(index: i, child: section),
              ],
            ],
          ),
        ),
        footer,
      ],
    );
  }
}

class _Sent extends ConsumerWidget {
  const _Sent({required this.sent});

  final SentReport sent;

  @override
  Widget build(BuildContext context, WidgetRef ref) => StateMessage(
    drawing: AppDrawing.meditating,
    title: 'Grazie!',
    message: sent.duplicate
        ? 'Il problema era già stato segnalato: abbiamo aggiunto la tua '
              'segnalazione alla #${sent.number}.'
        : 'La segnalazione è arrivata: è la #${sent.number} su GitHub.',
    actionLabel: sent.url.isEmpty ? null : 'Apri su GitHub',
    actionIcon: AppIcons.link,
    onAction: () => openLink(context, ref, sent.url),
  );
}
