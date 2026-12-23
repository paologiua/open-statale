import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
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
    final colors = context.colors;
    final grade = RegExp(r'^\d+').firstMatch(vote.trim())?.group(0);
    final honours = RegExp(
      r'^30\s*(L|e\s*lode)',
      caseSensitive: false,
    ).hasMatch(vote.trim());
    final row = MergeSemantics(
      child: Row(
        children: [
          if (honours)
            ValueTile('30L', tint: colors.sun)
          else if (grade != null)
            ValueTile(grade)
          else
            ValueTile.icon(AppIcons.certificate, tint: colors.mint),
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
                    if (grade == null && vote.isNotEmpty) sentenceCase(vote),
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
