import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/app_lock_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/lock/lock_screen.dart';

/// Covers the whole app, dialogs too, while it is locked. The pages stay as
/// they were below, out of reach of screen readers and keyboards.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final lock = ref.read(appLockProvider.notifier);
    _lifecycle = AppLifecycleListener(
      onHide: () => lock.leave(DateTime.now()),
      onShow: () => lock.comeBack(DateTime.now()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(appLockProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: locked,
          child: ExcludeSemantics(excluding: locked, child: widget.child),
        ),
        // It covers at once, and fades away.
        AnimatedSwitcher(
          duration: Duration.zero,
          reverseDuration: AppMotion.medium,
          child: locked ? const LockScreen() : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
