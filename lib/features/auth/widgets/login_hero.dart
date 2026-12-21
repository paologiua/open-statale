import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

/// Blue header of the login page: decoration, white logo and greeting.
///
/// [compact] hides the greeting, used while the keyboard is open.
class LoginHero extends StatelessWidget {
  const LoginHero({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final height = MediaQuery.sizeOf(context).height;
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.enter,
      constraints: BoxConstraints(
        minHeight: compact ? 0 : (height * 0.42).clamp(300, 420),
      ),
      decoration: BoxDecoration(gradient: colors.heroGradient),
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          const Positioned.fill(child: GeometricBackdrop()),
          SafeArea(
            bottom: false,
            child: Padding(
              // Extra bottom padding: the form panel overlaps the hero.
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xl,
                AppSpacing.page,
                AppSpacing.xxl + AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(height: 26, onDark: true),
                  AnimatedSize(
                    duration: AppMotion.fast,
                    curve: AppMotion.enter,
                    alignment: Alignment.topLeft,
                    child: compact
                        ? const SizedBox(width: double.infinity)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpacing.xxl),
                              AppText.display('Ciao!', color: colors.onHero),
                              const SizedBox(height: AppSpacing.sm),
                              AppText(
                                'Accedi con le credenziali di Ateneo per vedere carriera, esami e piano di studi.',
                                color: colors.onHeroMuted,
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
