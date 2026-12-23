import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/course_info/widgets/course_links.dart';
import 'package:open_statale/features/shared/external_mark.dart';
import 'package:open_statale/features/shared/open_link.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/course_info.dart';

/// The links of a course, who teaches it and its facts.
class CourseOverview extends ConsumerWidget {
  const CourseOverview({super.key, required this.info, this.group});

  final CourseInfo info;
  final StudentsCourse? group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = context.colors.primaryText;
    final single = info.teachers.length == 1;
    final rows = _rows();
    final blocks = [
      CourseLinks(info: info, group: group),
      if (info.teachers.isNotEmpty)
        AppTileGroup(
          label: single ? 'Docente' : 'Docenti',
          children: [
            for (final t in info.teachers) ...[
              AppTile(
                leading: AppIcon(AppIcons.teacher, color: color),
                title: personName(t.name),
                subtitle: t.officeHours.isEmpty
                    ? null
                    : 'Ricevimento: ${t.officeHours.join(' · ')}',
              ),
              if (t.website.isNotEmpty)
                AppTile(
                  leading: AppIcon(AppIcons.website, color: color),
                  title: single
                      ? 'Sito del docente'
                      : 'Sito di ${personName(t.name)}',
                  subtitle: Uri.tryParse(t.website)?.host ?? t.website,
                  trailing: const ExternalMark(),
                  onPress: () => openLink(context, ref, t.website),
                ),
            ],
          ],
        ),
      if (rows.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader('Dettagli'),
            DetailRows(rows: rows),
          ],
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, block) in blocks.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xxl),
          Appear(index: i, child: block),
        ],
      ],
    );
  }

  List<DetailRow> _rows() {
    // "Esame" is already the label.
    final exam = [
      if (info.assessment.toLowerCase() != 'esame' || info.grading.isEmpty)
        info.assessment,
      info.grading,
    ].where((s) => s.isNotEmpty).join(', ');
    return [
      if (info.cfu.isNotEmpty) DetailRow('Crediti', '${info.cfu} CFU'),
      if (info.hours.isNotEmpty) DetailRow('Ore', info.hours),
      if (info.period.isNotEmpty)
        DetailRow('Periodo', _capitalize(info.period)),
      if (info.ssd.isNotEmpty) DetailRow('Settore', info.ssd),
      if (info.language.isNotEmpty)
        DetailRow('Lingua', sentenceCase(info.language)),
      if (exam.isNotEmpty) DetailRow('Esame', _capitalize(exam)),
      for (final degree in info.degreeCourses) _degree(degree),
    ];
  }

  /// "Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26": the
  /// degree course, and who it is for below.
  static DetailRow _degree(String text) {
    final cut = text.indexOf('-immatricolati');
    return DetailRow(
      'Corso di laurea',
      cut < 0 ? text : text.substring(0, cut),
      note: cut < 0 ? '' : _capitalize(text.substring(cut + 1)),
    );
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
