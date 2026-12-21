import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

/// The details of the point selected on a chart. Always two lines below the
/// value, so that the chart stays still while the finger moves along it.
class ChartReadout extends StatelessWidget {
  const ChartReadout({
    super.key,
    required this.value,
    required this.title,
    required this.detail,
  });

  final String value;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    // The chart itself says the selected point.
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(value, variant: AppTextVariant.metric),
        const SizedBox(height: AppSpacing.xs),
        AppText(title, variant: AppTextVariant.label, maxLines: 1),
        AppText.caption(detail, maxLines: 1),
      ],
    ),
  );
}
