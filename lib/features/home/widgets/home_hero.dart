import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/student_data.dart';

/// Blue band at the top of Home: logo, the avatar that opens the profile,
/// greeting and two glass tiles with the average and the CFU progress. Runs
/// under the status bar.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key, required this.data, this.onOpenCareer});

  final StudentData data;
  final VoidCallback? onOpenCareer;

  static const _radius = BorderRadius.vertical(
    bottom: Radius.circular(AppRadii.xl + 4),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = data.profile;
    final career = data.career;
    final name = firstName(profile.name);
    final planned = plannedCfu(data.curriculum);
    final progress = planned > 0 ? career.totalCfu / planned : 0.0;
    final average = formatAverage(data.average);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: colors.heroGradient,
        borderRadius: _radius,
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: Stack(
          children: [
            const Positioned.fill(child: GeometricBackdrop()),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.md,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AppLogo(height: 22, onDark: true),
                        const Spacer(),
                        AppPressable(
                          semanticLabel: 'Profilo',
                          onPress: () =>
                              Navigator.of(context).pushNamed('/profile'),
                          child: Padding(
                            // 44 points to tap, around a 38-point avatar.
                            padding: const EdgeInsets.all(3),
                            child: ExcludeSemantics(
                              child: AppAvatar(
                                name: profile.name,
                                tint: colors.sky,
                                size: 38,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppText.headline(
                      name.isEmpty ? 'Ciao!' : 'Ciao, $name',
                      color: colors.onHero,
                      maxLines: 1,
                    ),
                    if (profile.degree.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      AppText(
                        [
                          degreeLabel(profile.degreeType, profile.degree),
                          if (profile.year > 0) '${profile.year}° anno',
                        ].join(' · '),
                        variant: AppTextVariant.bodySmall,
                        color: colors.onHeroMuted,
                        maxLines: 2,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    BentoRow(
                      tiles: [
                        BentoTile(
                          flex: 3,
                          child: AppGlass(
                            onPress: onOpenCareer,
                            semanticLabel: 'Media $average, apri la carriera',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    AppIcon(
                                      AppIcons.average,
                                      size: 18,
                                      color: colors.onHeroMuted,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    AppText(
                                      'Media',
                                      variant: AppTextVariant.label,
                                      color: colors.onHeroMuted,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.md),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: AppText(
                                    average,
                                    variant: AppTextVariant.displayLarge,
                                    color: colors.onHero,
                                  ),
                                ),
                                AppText(
                                  career.recordedExamsNumber == 1
                                      ? 'su 1 esame'
                                      : 'su ${career.recordedExamsNumber} esami',
                                  variant: AppTextVariant.caption,
                                  color: colors.onHeroMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        BentoTile(
                          flex: 2,
                          child: AppGlass(
                            onPress: onOpenCareer,
                            semanticLabel: 'Crediti, apri la carriera',
                            child: Center(
                              child: ProgressRing(
                                value: progress,
                                size: 92,
                                stroke: 9,
                                color: colors.onHero,
                                trackColor: const Color(0x33FFFFFF),
                                semanticLabel:
                                    'CFU acquisiti: ${formatCfu(career.totalCfu)}'
                                    '${planned > 0 ? ' su ${formatCfu(planned)}' : ''}',
                                center: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppText(
                                      formatCfu(career.totalCfu),
                                      variant: AppTextVariant.title,
                                      color: colors.onHero,
                                    ),
                                    AppText(
                                      'CFU',
                                      variant: AppTextVariant.label,
                                      color: colors.onHeroMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
