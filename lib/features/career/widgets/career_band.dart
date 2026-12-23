import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/student_data.dart';

/// The mint band of the Career tab, as tall as the one of Home: how far the
/// degree is, in a few words and in credits.
class CareerBand extends StatelessWidget {
  const CareerBand({super.key, required this.data, this.inset = 0});

  final StudentData data;

  /// See [IllustratedHero.inset].
  final double inset;

  @override
  Widget build(BuildContext context) {
    final earned = data.career.totalCfu;
    final planned = plannedCfu(data.curriculum);
    return IllustratedHero(
      color: context.colors.artMint,
      overline: 'Carriera',
      title: careerTitle(earned: earned, planned: planned),
      message: careerMessage(earned: earned, planned: planned),
      drawing: AppDrawing.meditating,
      inset: inset,
      drawingWidth: 0.66,
      // The arms are open: the text stays above the drawing.
      clearWidth: 1,
      clearHeight: 0,
    );
  }
}
