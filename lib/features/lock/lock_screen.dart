import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/app_lock_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/lock/unlock_method_look.dart';
import 'package:open_statale/features/splash/splash_scene.dart';

/// The splash, still, while Face ID, or the like, is asked for. Only if that
/// fails there are words, and a tap anywhere asks again.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  bool _busy = false;

  /// Asked at least once, in vain.
  bool _failed = false;

  /// Going back to the login, which may wait for the network.
  bool _leaving = false;
  AppLifecycleListener? _resumed;

  @override
  void initState() {
    super.initState();
    // The system shows its prompt only over an app in the foreground.
    if (WidgetsBinding.instance.lifecycleState
        case null || AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    } else {
      _resumed = AppLifecycleListener(
        onResume: () {
          _resumed?.dispose();
          _resumed = null;
          _unlock();
        },
      );
    }
  }

  @override
  void dispose() {
    _resumed?.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy || !mounted) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _unlock() => _run(() async {
    await ref.read(appLockProvider.notifier).unlock();
    // Once unlocked this page only fades away.
    if (mounted && ref.read(appLockProvider)) _failed = true;
  });

  Future<void> _usePassword() => _run(() async {
    _leaving = true;
    try {
      await ref.read(appLockProvider.notifier).usePassword();
    } finally {
      _leaving = false;
    }
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    // Screen readers have the words to press.
    excludeFromSemantics: true,
    onTap: _failed && !_busy ? _unlock : null,
    child: SplashScene(
      below: _leaving
          ? const AppSpinner.onHero()
          : _failed && !_busy
          ? Appear(child: _retry(context))
          : null,
    ),
  );

  Widget _retry(BuildContext context) {
    final ink = context.colors.ink;
    final method = ref.watch(appLockSettingProvider).value?.method;
    return Column(
      children: [
        AppPressable(
          onPress: _unlock,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(method?.icon ?? AppIcons.lock, size: 24, color: ink),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: AppText(
                    'Tocca per sbloccare',
                    variant: AppTextVariant.subtitle,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        ),
        AppPressable(
          onPress: _usePassword,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Center(
              heightFactor: 1,
              child: AppText(
                'Accedi con la password',
                variant: AppTextVariant.bodySmall,
                color: ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
