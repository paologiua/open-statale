import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/student_data.dart';

/// The band of the Career tab: the credits, and a person who walks over the
/// exams, a block each, to the degree.
class CareerBand extends StatelessWidget {
  const CareerBand({super.key, required this.data});

  final StudentData data;

  static const _drawing = AppDrawing.strolling;

  /// Where the front foot is in the drawing, from its left side.
  static const _foot = 0.66;

  /// Where the front shoe ends.
  static const _toe = 0.82;
  static const _capSize = 36.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final earned = data.career.totalCfu;
    final planned = plannedCfu(data.curriculum);
    final exams = data.career.recordedExamsNumber;
    final missing = planned - earned;
    final (:done, :left) = careerPath(data);

    return ColoredBox(
      color: colors.artLilac,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xl,
          AppSpacing.page,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, box) {
                final number = formatCfu(earned);
                final unit = planned > 0
                    ? 'CFU su ${formatCfu(planned)}'
                    : 'CFU acquisiti';
                // The walker keeps clear of the text on the left.
                final start =
                    math.max(
                      _width(context, number, AppTypography.metricLarge),
                      _width(context, unit, AppTypography.bodyStrong),
                    ) +
                    AppSpacing.lg;
                // The shoe stops before the cap, the arms may go over it.
                final end = box.maxWidth - _capSize - AppSpacing.xs;
                final width = math
                    .min((end - start) / _toe, box.maxWidth - start)
                    .clamp(0.0, 168.0);
                final progress = planned > 0
                    ? (earned / planned).clamp(0.0, 1.0)
                    : 0.0;
                final x = math.max(
                  start,
                  math.min(
                    box.maxWidth * progress - width * _foot,
                    math.min(end - width * _toe, box.maxWidth - width),
                  ),
                );
                return ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 208),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: AppText(
                              'Carriera',
                              variant: AppTextVariant.subtitle,
                              color: colors.ink,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          AppText(
                            number,
                            variant: AppTextVariant.metricLarge,
                            color: colors.ink,
                          ),
                          AppText(
                            unit,
                            variant: AppTextVariant.bodyStrong,
                            color: colors.ink,
                          ),
                        ],
                      ),
                      if (planned > 0)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: AppIcon(
                            AppIcons.careerActive,
                            size: _capSize,
                            color: colors.ink,
                          ),
                        ),
                      Positioned(
                        left: x,
                        bottom: 0,
                        child: AppIllustration(
                          _drawing,
                          width: width,
                          height: width / _drawing.aspectRatio,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            if (planned > 0) ...[
              ExcludeSemantics(
                child: _Path(done: done, left: left),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.md,
                children: [
                  AppText(
                    exams == 1 ? '1 esame fatto' : '$exams esami fatti',
                    variant: AppTextVariant.bodySmall,
                    color: colors.ink,
                  ),
                  AppText(
                    missing <= 0
                        ? 'Piano completato!'
                        : 'Mancano ${formatCfu(missing)} CFU',
                    variant: AppTextVariant.bodySmall,
                    color: colors.ink,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static double _width(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

class _Path extends StatelessWidget {
  const _Path({required this.done, required this.left});

  final List<double> done;
  final List<double> left;

  @override
  Widget build(BuildContext context) {
    final blocks = [
      for (final cfu in done) (cfu, context.colors.feature),
      for (final cfu in left) (cfu, const Color(0xFFFFFFFF)),
    ];
    return SizedBox(
      height: 16,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (cfu, color)) in blocks.indexed) ...[
            if (i > 0) SizedBox(width: blocks.length > 24 ? 2 : 3),
            Expanded(
              flex: math.max(1, (cfu * 10).round()),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
