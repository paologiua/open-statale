import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/career/career_format.dart';
import 'package:open_statale/features/career/widgets/average_forecast_chart.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/models/student_data.dart';

/// The average and the starting grade of the degree, how the average got
/// there and where it can go by the end of the study plan.
class CareerAverage extends StatelessWidget {
  const CareerAverage({super.key, required this.data});

  final StudentData data;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final weighted = data.hasWeightedAverage;
    final forecast = AverageForecast(data);
    // The best is violet, the worst grey, the one in between is paler.
    Color colorOf(ForecastPath path) => switch (path.grade) {
      30 => colors.primary,
      18 => colors.mutedForeground,
      _ => Color.lerp(colors.primary, colors.background, 0.45)!,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    weighted ? 'Media ponderata' : 'Media',
                    variant: AppTextVariant.bodyStrong,
                  ),
                  AppText(
                    formatAverage(data.average),
                    variant: AppTextVariant.metricLarge,
                  ),
                ],
              ),
            ),
            if (weighted)
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      'Base di laurea',
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                    ),
                    AppText.title(
                      '${formatAverage(data.transcript.graduationBase)}/110',
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (forecast.history.length > 1 || forecast.paths.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          AverageForecastChart(forecast: forecast, colorOf: colorOf),
        ],
        if (forecast.paths.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          _ForecastBox(data: data, forecast: forecast, colorOf: colorOf),
        ],
      ],
    );
  }
}

/// The end of each path in numbers, on a violet tint.
class _ForecastBox extends StatelessWidget {
  const _ForecastBox({
    required this.data,
    required this.forecast,
    required this.colorOf,
  });

  final StudentData data;
  final AverageForecast forecast;
  final Color Function(ForecastPath) colorOf;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.xl - 4),
    decoration: BoxDecoration(
      color: context.colors.violet.background,
      borderRadius: AppRadii.lgAll,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppText.title('Dove puoi arrivare'),
        _Muted(
          'Ti mancano ${formatCfu(forecast.missing)} CFU di esami'
          '${forecast.withoutFinalExam ? ', prova finale esclusa' : ''}.',
        ),
        const SizedBox(height: AppSpacing.sm),
        const _Muted('È una stima: ogni corso ha le sue regole.'),
        const SizedBox(height: AppSpacing.lg),
        const ExcludeSemantics(
          child: _Row(
            first: _Muted('Se prendi'),
            second: _Muted('Media'),
            third: _Muted('Base'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final path in forecast.paths) _path(context, path),
      ],
    ),
  );

  Widget _path(BuildContext context, ForecastPath path) {
    final colors = context.colors;
    final average = formatAverage(path.average);
    final base = formatAverage(path.average * 110 / 30);
    return Semantics(
      label: 'Se prendi tutti ${path.grade}: media $average, base $base su 110',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Color.lerp(colors.violet.background, colors.primary, 0.2)!,
            ),
          ),
        ),
        child: _Row(
          first: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: colorOf(path),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'Tutti ${path.grade}',
                      variant: AppTextVariant.bodyStrong,
                    ),
                    _Muted(switch (path.grade) {
                      30 => 'Il massimo',
                      18 => 'Il minimo',
                      _ => 'La tua media',
                    }),
                  ],
                ),
              ),
            ],
          ),
          second: _Value(
            average,
            formatChange(from: data.average, to: path.average),
          ),
          third: _Value(base, 'su 110'),
        ),
      ),
    );
  }
}

/// The columns of the forecast: they shrink their text rather than wrap it.
class _Row extends StatelessWidget {
  const _Row({required this.first, required this.second, required this.third});

  final Widget first;
  final Widget second;
  final Widget third;

  static Widget _right(Widget child) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerRight,
    child: child,
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(flex: 10, child: first),
      const SizedBox(width: AppSpacing.sm),
      Expanded(flex: 6, child: _right(second)),
      const SizedBox(width: AppSpacing.md),
      Expanded(flex: 7, child: _right(third)),
    ],
  );
}

class _Value extends StatelessWidget {
  const _Value(this.value, this.note);

  final String value;
  final String note;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [AppText.title(value), _Muted(note)],
  );
}

/// Secondary text on the violet tint.
class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppText(
      text,
      variant: AppTextVariant.bodySmall,
      color: Color.lerp(colors.foreground, colors.violet.background, 0.25),
    );
  }
}
