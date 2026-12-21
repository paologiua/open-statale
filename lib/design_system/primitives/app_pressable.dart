import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../tokens/app_motion.dart';

/// Gives any surface a soft "squish" when pressed, with a light haptic.
///
/// Respects reduced motion: then it only fades a little.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    required this.onPress,
    this.semanticLabel,
    this.scale = 0.98,
  });

  final Widget child;
  final VoidCallback? onPress;
  final String? semanticLabel;
  final double scale;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _down = false;

  void _set(bool down) {
    if (widget.onPress == null || _down == down) return;
    setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    final enabled = widget.onPress != null;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                widget.onPress!();
              }
            : null,
        child: AnimatedScale(
          scale: _down && !reduced ? widget.scale : 1,
          duration: AppMotion.press,
          curve: _down ? AppMotion.exit : AppMotion.playful,
          child: AnimatedOpacity(
            opacity: _down && reduced ? 0.8 : 1,
            duration: AppMotion.press,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
