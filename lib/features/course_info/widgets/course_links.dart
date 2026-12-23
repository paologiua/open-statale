import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/course_info/course_info_format.dart';
import 'package:open_statale/features/shared/external_mark.dart';
import 'package:open_statale/features/shared/open_link.dart';
import 'package:open_statale/models/course_info.dart';

/// Where a course can be found out of the app: its sites, its Telegram
/// group and its page on the university site.
class CourseLinks extends ConsumerWidget {
  const CourseLinks({super.key, this.info, this.group});

  /// Null when the page of unimi.it can't be loaded.
  final CourseInfo? info;
  final StudentsCourse? group;

  /// Whether there is any.
  static bool any(CourseInfo? info, StudentsCourse? group) =>
      info != null ||
      (group?.telegramUrl ?? '').isNotEmpty ||
      (group?.arielLinks ?? const []).isNotEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = this.info;
    final group = this.group;
    final sites = info?.teachingSites ?? const <CourseLink>[];
    return AppTileGroup(
      children: [
        for (final site in sites)
          _link(
            context,
            ref,
            icon: AppIcons.teachingSite,
            title: _isMyAriel(site.url) ? 'MyAriel' : 'Sito del corso',
            subtitle: withAccents(site.label),
            url: site.url,
          ),
        // Older, from the students: only without one from the university.
        if (sites.isEmpty)
          for (final site in group?.arielLinks ?? const <CourseLink>[])
            _link(
              context,
              ref,
              icon: AppIcons.teachingSite,
              title: 'Ariel',
              subtitle: '${Uri.parse(site.url).host} · da StudentiUniMi',
              url: site.url,
            ),
        if (group != null && group.telegramUrl.isNotEmpty)
          _link(
            context,
            ref,
            icon: AppIcons.telegram,
            title: 'Gruppo Telegram',
            subtitle: group.groupTitle.isEmpty
                ? 'Network StudentiUniMi'
                : group.groupTitle,
            url: group.telegramUrl,
          ),
        if (info != null)
          _link(
            context,
            ref,
            icon: AppIcons.website,
            title: 'Pagina su unimi.it',
            subtitle: info.academicYear.isEmpty
                ? ''
                : 'A.A. ${info.academicYear}',
            url: info.url,
          ),
      ],
    );
  }

  static AppTile _link(
    BuildContext context,
    WidgetRef ref, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String url,
  }) => AppTile(
    leading: AppIcon(icon, color: context.colors.primaryText),
    title: title,
    subtitle: subtitle.isEmpty ? null : subtitle,
    trailing: const ExternalMark(),
    onPress: () => openLink(context, ref, url),
  );

  static bool _isMyAriel(String url) =>
      Uri.tryParse(url)?.host == 'myariel.unimi.it';
}
