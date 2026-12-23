import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/profile/widgets/profile_hero.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/open_link.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

/// The student's profile, fees, services, help and the logout, opened from
/// the avatar on Home.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const prepaidCardUrl =
      'https://www.unimi.it/it/studiare/servizi-gli-studenti/badge-carta-la-statale/carta-flash-studio-la-statale';

  /// The student offices: InformaStudenti and their call center.
  static const helpUrl = 'https://www.unimi.it/it/node/359';

  static const _outside = AppIcon(
    AppIcons.link,
    size: 18,
    semanticLabel: 'Si apre fuori dall\'app',
  );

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
    final fees = data.fees;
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
              AppIcons.fees,
              tint: colors.amber,
              size: 18,
              boxSize: 34,
            ),
            title: 'Tasse',
            subtitle: fees.items.isEmpty
                ? 'Nessun pagamento'
                : fees.toPay > 0
                ? 'Da pagare: ${formatEuro(fees.toPay)}'
                : 'Tutto pagato',
            onPress: () => Navigator.of(context).pushNamed('/fees'),
          ),
          AppTile(
            leading: AppIcon.tinted(
              AppIcons.services,
              tint: colors.violet,
              size: 18,
              boxSize: 34,
            ),
            title: 'Servizi',
            subtitle: 'Certificati, borse, estero e lavoro',
            onPress: () => Navigator.of(context).pushNamed('/services'),
          ),
          AppTile(
            leading: AppIcon.tinted(
              AppIcons.mail,
              tint: colors.sky,
              size: 18,
              boxSize: 34,
            ),
            title: 'Posta',
            subtitle: 'La tua casella di Ateneo su Outlook',
            trailing: _outside,
            onPress: () => openMailbox(context, ref),
          ),
        ],
      ),
      AppTileGroup(
        label: 'Carta La Statale',
        children: [
          AppTile(
            leading: AppIcon.tinted(
              AppIcons.badge,
              tint: colors.sky,
              size: 18,
              boxSize: 34,
            ),
            title: 'Usala come prepagata',
            subtitle: 'Per ricevere borse e contributi',
            trailing: _outside,
            onPress: () => openLink(context, ref, prepaidCardUrl),
          ),
          AppTile(
            leading: AppIcon.tinted(
              AppIcons.closed,
              tint: colors.sky,
              size: 18,
              boxSize: 34,
            ),
            title: 'Blocca la carta',
            subtitle: 'Se l\'hai persa o te l\'hanno rubata',
            onPress: () => _blockCard(context, ref),
          ),
        ],
      ),
      AppTileGroup(
        label: 'Aiuto',
        children: [
          AppTile(
            leading: AppIcon.tinted(
              AppIcons.assistance,
              tint: colors.emerald,
              size: 18,
              boxSize: 34,
            ),
            title: 'InformaStudenti',
            subtitle: 'Segreterie e call center',
            trailing: _outside,
            onPress: () => openLink(context, ref, helpUrl),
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

/// Asks first: nobody has seen whether the university's page does.
Future<void> _blockCard(BuildContext context, WidgetRef ref) async {
  final confirmed = await showAppConfirmDialog(
    context: context,
    icon: AppIcons.closed,
    title: 'Bloccare la carta?',
    message:
        'Si apre il servizio di Ateneo che blocca la tua Carta La Statale. '
        'Continua solo se l\'hai persa o te l\'hanno rubata.',
    confirmLabel: 'Continua',
    destructive: true,
  );
  if (confirmed && context.mounted) {
    await ref
        .read(unimiWebOpenerProvider)
        .open(context, UnimiWebPage.blockCard);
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
