import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/grade_tile.dart';
import 'package:open_statale/features/shared/text_case.dart';

/// A recorded exam: the grade in a big tile, yellow with honours, then the
/// name and its [details]. A pass without a grade shows a seal, and what
/// unimia calls it in the details.
class GradeRow extends StatelessWidget {
  const GradeRow({
    super.key,
    required this.course,
    required this.vote,
    required this.details,
    this.onPress,
  });

  final String course;

  /// As shown by unimia: "28", "30L", "APPR".
  final String vote;
  final List<String> details;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final hasGrade = vote.trim().startsWith(RegExp(r'\d'));
    final row = MergeSemantics(
      child: Row(
        children: [
          GradeTile(vote),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  courseTitle(course),
                  variant: AppTextVariant.bodyStrong,
                ),
                AppText(
                  [
                    if (!hasGrade && vote.isNotEmpty) sentenceCase(vote),
                    ...details,
                  ].where((d) => d.isNotEmpty).join(', '),
                  variant: AppTextVariant.bodySmall,
                  tone: AppTextTone.muted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return onPress == null ? row : AppPressable(onPress: onPress, child: row);
  }
}
