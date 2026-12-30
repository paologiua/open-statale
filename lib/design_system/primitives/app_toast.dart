import 'dart:async';

import 'package:flutter/widgets.dart';

import '../tokens/app_motion.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_text.dart';

/// What an [AppToast] says.
class AppToastMessage {
  const AppToastMessage(
    this.text, {
    required this.icon,
    this.duration = AppToast.duration,
  });

  final String text;
  final IconData icon;

  /// Longer for more than a few words.
  final Duration duration;
}

/// A few words on what a tap has done, at the bottom of a page for
/// [duration], or as long as its message says. Never the only place where something important is said. With a
/// screen reader on it stays until [message] changes.
class AppToast extends StatefulWidget {
  const AppToast({super.key, required this.message, required this.onDone});

  static const duration = Duration(seconds: 4);

  /// Nothing is shown when null. A new one starts the time again.
  final AppToastMessage? message;

  /// The time is over: [message] should become null.
  final VoidCallback onDone;

  @override
  State<AppToast> createState() => _AppToastState();
}

class _AppToastState extends State<AppToast> {
  Timer? _timer;

  void _start() {
    _timer?.cancel();
    final message = widget.message;
    if (message == null) return;
    _timer = Timer(message.duration, () {
      if (!MediaQuery.accessibleNavigationOf(context)) widget.onDone();
    });
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(AppToast old) {
    super.didUpdateWidget(old);
    if (old.message != widget.message) _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final reduced = AppMotion.reduced(context);
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : AppMotion.medium,
      reverseDuration: reduced ? Duration.zero : AppMotion.fast,
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exit,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.4),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: message == null
          ? const SizedBox(width: double.infinity)
          : _Toast(message, key: ObjectKey(message)),
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast(this.message, {super.key});

  final AppToastMessage message;

  @override
  Widget build(BuildContext context) {
    // The colours the other way round, to stand out from the cards below.
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.foreground,
        borderRadius: AppRadii.mdAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            AppIcon(message.icon, size: 20, color: colors.background),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: AppText(
                  message.text,
                  variant: AppTextVariant.bodySmall,
                  color: colors.background,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
