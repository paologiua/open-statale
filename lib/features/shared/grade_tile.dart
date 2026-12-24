import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

/// The grade that opens a row, yellow with honours. A pass without a grade is
/// a seal; an exam not passed or not taken, a dash on grey.
class GradeTile extends StatelessWidget {
  const GradeTile(this.vote, {super.key, this.failed = false});

  /// As the portal writes it: "28", "30L", "APPR", "Respinto".
  final String vote;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = vote.trim();
    final grade = RegExp(r'^\d+').firstMatch(text)?.group(0);
    if (RegExp(r'^30\s*(L|e\s*lode)', caseSensitive: false).hasMatch(text)) {
      return ValueTile('30L', tint: colors.sun);
    }
    if (grade != null) return ValueTile(grade);
    return failed
        ? ValueTile.icon(
            AppIcons.none,
            tint: AppTint(
              background: colors.muted,
              foreground: colors.mutedForeground,
            ),
          )
        : ValueTile.icon(AppIcons.certificate, tint: colors.mint);
  }
}
