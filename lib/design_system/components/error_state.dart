import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../theme/app_theme.dart';
import '../primitives/app_illustration.dart';
import 'state_message.dart';

/// Shown when data could not be loaded, with a retry button and, under an
/// [ErrorReporting], a button to report the problem. With [onOpenSite] what is
/// missing may be on the site, and going there comes first.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.title = 'Ops, qualcosa è andato storto',
    this.message = 'Impossibile caricare i dati da unimia. Controlla la connessione e riprova.',
    required this.onRetry,
    this.retrying = false,
    this.siteLabel,
    this.onOpenSite,
    this.error,
  }) : assert((siteLabel == null) == (onOpenSite == null));

  final String title;
  final String message;
  final VoidCallback onRetry;

  /// While it tries again, if this stays on screen.
  final bool retrying;
  final String? siteLabel;
  final VoidCallback? onOpenSite;

  /// What went wrong, for the report.
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final reporting = ErrorReporting.maybeOf(context);
    final report = reporting != null && reporting.canReport(error);
    final site = onOpenSite != null;
    const retry = 'Riprova';
    final reportLabel = report ? 'Segnala il problema' : null;
    final onReport = report ? () => reporting.onReport(context, error) : null;
    return StateMessage(
      drawing: AppDrawing.clumsy,
      surface: context.colors.artPeach,
      title: title,
      message: message,
      actionLabel: site ? siteLabel : retry,
      actionIcon: site ? AppIcons.link : AppIcons.refresh,
      onAction: site ? onOpenSite : onRetry,
      actionLoading: !site && retrying,
      secondaryLabel: site ? retry : reportLabel,
      secondaryIcon: site ? AppIcons.refresh : AppIcons.report,
      onSecondary: site ? onRetry : onReport,
      secondaryLoading: site && retrying,
      tertiaryLabel: site ? reportLabel : null,
      tertiaryIcon: AppIcons.report,
      onTertiary: onReport,
    );
  }
}

/// Lets the [ErrorState]s below offer to report what went wrong. The design
/// system doesn't know how reports are made: [onReport] does.
class ErrorReporting extends InheritedWidget {
  const ErrorReporting({
    super.key,
    required this.onReport,
    required this.canReport,
    required super.child,
  });

  final void Function(BuildContext context, Object? error) onReport;

  /// False for errors that aren't worth a report, such as no network.
  final bool Function(Object? error) canReport;

  static ErrorReporting? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ErrorReporting>();

  @override
  bool updateShouldNotify(ErrorReporting oldWidget) =>
      onReport != oldWidget.onReport || canReport != oldWidget.canReport;
}
