import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/app_lock_controller.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shell/main_shell.dart';
import 'package:open_statale/features/splash/splash_scene.dart';

/// Goes on from the system's launch screen, which has the same yellow and
/// the same drawing, small: here it grows past the edges and the logo shows.
/// It stays for [SplashScreen.stay], or until the saved session is checked if
/// that takes longer.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  /// The check is often instant: without this nobody would see the page.
  static const stay = Duration(seconds: 1);

  /// The check usually ends before: then nobody sees that there was a wait.
  static const patience = Duration(seconds: 1);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final _stay = AnimationController(
    vsync: this,
    duration: SplashScreen.stay,
    // It is a time to stay, not only a movement: reduced motion keeps it.
    animationBehavior: AnimationBehavior.preserve,
  );

  /// Starts once the system's screen, which fades out, is gone.
  late final _grow = CurvedAnimation(
    parent: _stay,
    curve: const Interval(0.2, 0.52, curve: AppMotion.enter),
  );
  Timer? _timer;
  bool _slow = false;
  bool _checked = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen.patience, () => setState(() => _slow = true));
    // Leave the splash once the saved session has been checked.
    ref.listenManual(authControllerProvider, (_, auth) {
      if (auth.isLoading) return;
      _timer?.cancel();
      _checked = true;
      _leave();
    }, fireImmediately: true);
    _stay
      ..addStatusListener((_) => _leave())
      ..forward();
  }

  /// Goes on when both the check and the stay are over.
  Future<void> _leave() async {
    if (!_checked || !_stay.isCompleted || _left) return;
    _left = true;
    // Before the pages of the student are built under it.
    await ref.read(appLockProvider.notifier).enter();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pushReplacement(_shellRoute());
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _grow.dispose();
    _stay.dispose();
    super.dispose();
  }

  /// The next page rises over the splash: its band has the same yellow, so
  /// what one sees coming up is the white panel.
  static Route<void> _shellRoute() => PageRouteBuilder<void>(
    settings: const RouteSettings(name: '/main'),
    transitionDuration: AppMotion.medium,
    pageBuilder: (_, __, ___) => const MainShell(),
    transitionsBuilder: (context, animation, _, child) =>
        AppMotion.reduced(context)
        ? FadeTransition(opacity: animation, child: child)
        : SlideTransition(
            position: Tween(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).chain(CurveTween(curve: AppMotion.enter)).animate(animation),
            child: child,
          ),
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _grow,
    builder: (context, _) =>
        SplashScene(progress: _grow.value, below: _slow ? _wait() : null),
  );

  Widget _wait() => Appear(
    child: Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const ExcludeSemantics(child: AppSpinner.onHero()),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: AppText(
              'Controllo l\'accesso',
              variant: AppTextVariant.subtitle,
              color: context.colors.ink,
            ),
          ),
        ],
      ),
    ),
  );
}
