import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/profile_data.dart';

/// The profile as a digital student card: logo, avatar, name, student
/// number and degree course on solid violet.
class ProfileHero extends StatelessWidget {
  const ProfileHero({super.key, required this.profile});

  final ProfileData profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final degree = degreeLabel(profile.degreeType, profile.degree);

    return AppCard.solid(
      color: colors.feature,
      semanticLabel: 'Tessera studente',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppLogo(height: 18, color: colors.onFeature),
              const Spacer(),
              AppText(
                'TESSERA STUDENTE',
                variant: AppTextVariant.label,
                color: colors.onFeatureMuted,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Color(0x40FFFFFF),
                  shape: BoxShape.circle,
                ),
                child: AppAvatar(
                  name: profile.name,
                  tint: colors.violet,
                  size: 64,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.title(
                      titleCase(profile.name),
                      color: colors.onFeature,
                      maxLines: 2,
                    ),
                    if (degree.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      AppText(
                        degree,
                        variant: AppTextVariant.bodySmall,
                        color: colors.onFeatureMuted,
                        maxLines: 2,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (profile.serialNumber.isNotEmpty)
                  Expanded(
                    child: _Field(
                      label: 'Matricola',
                      value: profile.serialNumber,
                    ),
                  ),
                if (profile.serialNumber.isNotEmpty && profile.year > 0)
                  const SizedBox(width: AppSpacing.md),
                if (profile.year > 0)
                  Expanded(
                    child: _Field(label: 'Anno', value: '${profile.year}°'),
                  ),
                if (profile.lastEnrolmentYear.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _Field(
                      label: 'A.A.',
                      value: profile.lastEnrolmentYear,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            label,
            variant: AppTextVariant.caption,
            color: colors.onFeatureMuted,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AppText(
              value,
              variant: AppTextVariant.subtitle,
              color: colors.onFeature,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
