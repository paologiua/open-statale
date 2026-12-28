import 'package:flutter/widgets.dart';

import '../tokens/app_motion.dart';

/// Fades and lifts its child in when first built. Give consecutive items an
/// increasing [index] for a light stagger. Skipped under reduced motion.
class Appear extends StatefulWidget {
  const Appear({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  /// The wait of the stagger is part of the animation: a timer would outlive
  /// a widget that goes away meanwhile.
  late final Duration _wait = AppMotion.stagger * widget.index.clamp(0, 8);
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _wait + AppMotion.medium,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _wait.inMilliseconds / (_wait + AppMotion.medium).inMilliseconds,
      1,
      curve: AppMotion.enter,
    ),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) _controller.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.06),
        end: Offset.zero,
      ).animate(_curve),
      child: widget.child,
    ),
  );
}
