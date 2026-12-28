import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/controllers/theme_mode_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/diagnostics/diagnostics_observer.dart';
import 'package:open_statale/diagnostics/issue_report.dart';
import 'package:open_statale/features/report/report_screen.dart';
import 'package:open_statale/features/lock/lock_gate.dart';
import 'package:open_statale/l10n/app_localizations.dart';
import 'package:open_statale/routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _recordCrashes(DiagnosticsLog.shared);
  await Hive.initFlutter();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(
    ProviderScope(
      retry: noRetry,
      observers: [DiagnosticsObserver()],
      child: const OpenStataleApp(),
    ),
  );
}

/// The errors nobody caught go to [log] too, to be reported. Flutter still
/// prints them as before.
void _recordCrashes(DiagnosticsLog log) {
  final present = FlutterError.onError;
  FlutterError.onError = (details) {
    log.record(
      DiagnosticKind.crash,
      where: details.library ?? 'Flutter',
      error: details.exception,
      stack: details.stack,
    );
    present?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    log.record(DiagnosticKind.crash, where: 'Dart', error: error, stack: stack);
    return false;
  };
}

/// Riverpod 3 retries a failed provider up to 10 times by itself. Not here:
/// each try is more requests to UniMI, and with "Resta connesso" more
/// logins. A failure shows "Riprova" instead.
Duration? noRetry(int retryCount, Object error) => null;

class OpenStataleApp extends ConsumerWidget {
  const OpenStataleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'openStatale',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.materialLight,
      darkTheme: AppTheme.materialDark,
      // Read while the splash shows, which is the same in both themes.
      themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
      // forui follows the brightness Material resolved.
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        final forui = dark ? AppTheme.forDark : AppTheme.forLight;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: forui.colors.systemOverlayStyle.copyWith(
            statusBarColor: const Color(0x00000000),
            systemNavigationBarColor: const Color(0x00000000),
            systemNavigationBarDividerColor: const Color(0x00000000),
          ),
          child: FTheme(
            data: forui,
            child: ErrorReporting(
              canReport: isReportable,
              onReport: openReport,
              child: LockGate(child: child!),
            ),
          ),
        );
      },
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routes: routes,
      initialRoute: '/splash',
    );
  }
}
