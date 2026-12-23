import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/design_system/design_system.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Leave the splash once the saved session has been checked.
    ref.listenManual(authControllerProvider, (_, auth) {
      if (auth.isLoading) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pushReplacementNamed(context, '/main');
      });
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final splash = ColoredBox(
      color: colors.hero,
      child: Center(
        child: Appear(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIllustration(AppDrawing.sittingReading, width: 260),
              const SizedBox(height: AppSpacing.xxl),
              AppLogo(height: 36, color: colors.ink),
              const SizedBox(height: AppSpacing.xxl),
              const AppSpinner.onHero(),
            ],
          ),
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0x00000000),
      ),
      child: splash,
    );
  }
}
