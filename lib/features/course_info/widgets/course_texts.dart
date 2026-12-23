import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/course_info.dart';

/// The program of each edition of a course. The one of a single edition
/// starts open at its first section.
class CourseProgram extends StatelessWidget {
  const CourseProgram({super.key, required this.editions});

  final List<CourseEdition> editions;

  static const _empty = AppText(
    'Il programma non è ancora pubblicato.',
    tone: AppTextTone.muted,
  );

  @override
  Widget build(BuildContext context) {
    if (editions.every((e) => e.sections.isEmpty)) return _empty;
    if (editions.length == 1) return _sections(editions.single, open: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, edition) in editions.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xxl),
          SectionHeader(sentenceCase(edition.name)),
          if (_details(edition) case final details when details.isNotEmpty) ...[
            AppText(
              details,
              variant: AppTextVariant.bodySmall,
              tone: AppTextTone.muted,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (edition.sections.isEmpty) _empty else _sections(edition),
        ],
      ],
    );
  }

  static String _details(CourseEdition edition) => [
    if (edition.coordinator.isNotEmpty)
      'Responsabile: ${personName(edition.coordinator)}',
    if (edition.period.isNotEmpty) sentenceCase(edition.period),
  ].join(' · ');

  static Widget _sections(CourseEdition edition, {bool open = false}) =>
      ExpandableGroup(
        children: [
          for (final (i, section) in edition.sections.indexed)
            ExpandableSection(
              title: sentenceCase(section.title),
              initiallyOpen: open && i == 0,
              child: CourseParagraphs(section.paragraphs),
            ),
        ],
      );
}

/// What a course teaches, to read at once.
class CourseObjectives extends StatelessWidget {
  const CourseObjectives({super.key, required this.info});

  final CourseInfo info;

  static bool has(CourseInfo info) =>
      info.objectives.isNotEmpty || info.outcomes.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final texts = [
      ('Obiettivi del corso', info.objectives),
      ('Risultati di apprendimento attesi', info.outcomes),
    ].where((t) => t.$2.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (title, paragraphs)) in texts.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title),
          CourseParagraphs(paragraphs),
        ],
      ],
    );
  }
}

/// Paragraphs as unimi.it writes them, where lists are lines starting with
/// a star or a dash.
class CourseParagraphs extends StatelessWidget {
  const CourseParagraphs(this.paragraphs, {super.key});

  final List<String> paragraphs;

  static final _bullet = RegExp(r'^[*•-]\s+');

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, p) in paragraphs.indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.sm),
        if (_bullet.firstMatch(p) case final match?)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ExcludeSemantics(child: AppText('•')),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: AppText(p.substring(match.end))),
            ],
          )
        else
          AppText(p),
      ],
    ],
  );
}
