import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

/// The yellow page with the drawing past the edges and the logo, shared by
/// the splash and the lock: from one to the other nothing moves.
class SplashScene extends StatelessWidget {
  const SplashScene({super.key, this.progress = 1, this.below});

  /// From 0, as on the system's launch screen, to 1.
  final double progress;

  /// Under the logo.
  final Widget? below;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: const Color(0x00000000),
    ),
    child: ColoredBox(
      color: context.colors.hero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screen = constraints.biggest;
          const ratio = 598 / 692;
          // As on the launch screen, then larger than the page.
          const small = Size(116, 116 / ratio);
          final large = Size(screen.width * 1.54, screen.width * 1.54 / ratio);
          final start = Rect.fromCenter(
            center: screen.center(Offset.zero),
            width: small.width,
            height: small.height,
          );
          final end =
              Offset(-screen.width * 0.27, screen.height * 0.39) & large;
          final t = AppMotion.reduced(context) ? 1.0 : progress;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fromRect(
                rect: Rect.lerp(start, end, t)!,
                child: const FittedBox(
                  child: AppIllustration(AppDrawing.reading, width: 600),
                ),
              ),
              Positioned(
                top: screen.height * 0.178,
                left: AppSpacing.page,
                right: AppSpacing.page,
                child: Opacity(
                  opacity: t,
                  child: Column(
                    children: [
                      const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AppLogo(height: 56),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      if (below != null) below!,
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
