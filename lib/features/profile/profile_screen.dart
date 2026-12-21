import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/profile/widgets/profile_hero.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/student_data.dart';

/// The student's profile and the logout, opened from the avatar on Home.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: const AppDetailHeader(title: 'Profilo'),
    body: StudentDataView(
      loading: (_) => const _ProfileSkeleton(),
      builder: (context, data) => _content(context, ref, data),
    ),
  );

  Widget _content(BuildContext context, WidgetRef ref, StudentData data) {
    final colors = context.colors;
    final sections = <Widget>[
      ProfileHero(profile: data.profile),
      AppTileGroup(
        label: 'Università',
        children: [
          AppTile(
            leading: AppIcon.tinted(
              AppIcons.personalData,
              tint: colors.blue,
              size: 18,
              boxSize: 34,
            ),
            title: 'Dati personali',
            onPress: () => Navigator.of(context).pushNamed('/personal-data'),
          ),
          AppTile(
            leading: AppIcon.tinted(
              AppIcons.curriculum,
              tint: colors.violet,
              size: 18,
              boxSize: 34,
            ),
            title: 'Piano di studi',
            onPress: () => Navigator.of(context).pushNamed('/curriculum'),
          ),
        ],
      ),
      AppTileGroup(
        children: [
          AppTile(
            leading: AppIcon(AppIcons.logout, color: colors.destructive),
            title: 'Esci',
            destructive: true,
            onPress: () {
              // Back to the shell, which shows the login once logged out.
              Navigator.of(context).popUntil((route) => route.isFirst);
              ref.read(authControllerProvider.notifier).logout();
            },
          ),
        ],
      ),
    ];

    return StudentRefresh(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xl),
        itemBuilder: (_, i) => Appear(index: i, child: sections[i]),
      ),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.page,
      AppSpacing.md,
      AppSpacing.page,
      0,
    ),
    children: const [
      AppSkeleton(height: 220, radius: AppRadii.lg),
      SizedBox(height: AppSpacing.xl),
      AppSkeleton(height: 112, radius: AppRadii.lg),
    ],
  );
}
