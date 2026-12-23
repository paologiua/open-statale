import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/open_link.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

/// The university's services the app has no screen for, the same unimia
/// links to: the ones to log in to open in the web view, the information
/// pages outside the app. A section of the profile.
class ServicesSection extends ConsumerWidget {
  const ServicesSection({super.key});

  static const erasmusUrl = 'https://www.unimi.it/it/node/274';
  static const alliance4euUrl = 'https://www.unimi.it/it/node/44868';
  static const workAbroadUrl = 'https://www.unimi.it/it/node/249';
  static const jobDeskUrl = 'https://www.unimi.it/it/node/12695';
  static const companiesUrl = 'https://www.unimi.it/it/node/272';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    AppTile tile(
      IconData icon,
      AppTint tint,
      String title,
      String subtitle, {
      UnimiWebPage? page,
      String? url,
    }) => AppTile(
      leading: AppIcon.tinted(icon, tint: tint),
      title: title,
      subtitle: subtitle,
      trailing: url == null
          ? null
          : const AppIcon(
              AppIcons.link,
              size: 18,
              semanticLabel: 'Si apre fuori dall\'app',
            ),
      onPress: () => page != null
          ? ref.read(unimiWebOpenerProvider).open(context, page)
          : openLink(context, ref, url!),
    );

    final groups = [
      AppTileGroup(
        label: 'Certificati',
        children: [
          tile(
            AppIcons.selfCertification,
            colors.violet,
            'Autocertificazioni',
            'Carriera, esami, piano e tasse',
            page: UnimiWebPage.selfCertifications,
          ),
          tile(
            AppIcons.certificate,
            colors.sun,
            'Certificati',
            'Con marca da bollo',
            page: UnimiWebPage.certificates,
          ),
        ],
      ),
      AppTileGroup(
        label: 'Agevolazioni',
        children: [
          tile(
            AppIcons.grants,
            colors.mint,
            'Borse, alloggi e mense',
            'Sportello del diritto allo studio',
            page: UnimiWebPage.grants,
          ),
          tile(
            AppIcons.time,
            colors.peach,
            'Iscrizione part-time',
            'Domanda online',
            page: UnimiWebPage.partTime,
          ),
          tile(
            AppIcons.healthCare,
            colors.sky,
            'Assistenza sanitaria',
            'Per chi risiede fuori dalla Lombardia',
            page: UnimiWebPage.healthCare,
          ),
          tile(
            AppIcons.studentJobs,
            colors.violet,
            'Collaborazioni studentesche',
            'Iscrizione ai bandi',
            page: UnimiWebPage.studentJobs,
          ),
        ],
      ),
      AppTileGroup(
        label: 'Estero',
        children: [
          tile(
            AppIcons.abroad,
            colors.sun,
            'Domanda Erasmus+',
            'Candidatura al bando',
            page: UnimiWebPage.erasmus,
          ),
          tile(
            AppIcons.courseInfo,
            colors.mint,
            'Informazioni su Erasmus+',
            'Bando e requisiti',
            url: erasmusUrl,
          ),
          tile(
            AppIcons.website,
            colors.peach,
            '4EU+',
            'Corsi nelle università partner',
            url: alliance4euUrl,
          ),
        ],
      ),
      AppTileGroup(
        label: 'Lavoro e stage',
        children: [
          tile(
            AppIcons.jobs,
            colors.sky,
            'Sportello lavoro',
            'Orientamento e consulenza',
            url: jobDeskUrl,
          ),
          tile(
            AppIcons.companies,
            colors.violet,
            'Incontri con le aziende',
            'Eventi e presentazioni',
            url: companiesUrl,
          ),
          tile(
            AppIcons.abroad,
            colors.sun,
            'Stage e lavoro all\'estero',
            'Opportunità fuori dall\'Italia',
            url: workAbroadUrl,
          ),
        ],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, group) in groups.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xl),
          Appear(index: i, child: group),
        ],
      ],
    );
  }
}
