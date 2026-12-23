import 'package:flutter/widgets.dart';

import '../primitives/app_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import 'band_page.dart';

/// A page about one thing, opened from a list: a low band in the [color] of
/// its area with the way back, a line of context and the title, then the
/// [children] on the panel, one section apart.
class BandDetailPage extends StatelessWidget {
  const BandDetailPage({
    super.key,
    required this.color,
    required this.title,
    this.context = '',
    required this.children,
    this.onRefresh,
  });

  /// Light enough for ink, in both themes.
  final Color color;
  final String title;

  /// Above the title: where it is, or when.
  final String context;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.ink;
    return BandPage(
      color: color,
      bar: BandBar(scrolledTitle: title),
      minHeight: 0,
      reserve: AppSpacing.xxl + AppSpacing.xl,
      onRefresh: onRefresh,
      words: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (this.context.isNotEmpty)
                AppText(
                  this.context,
                  variant: AppTextVariant.subtitle,
                  color: ink,
                  maxLines: context.largeText ? 4 : 2,
                  overflow: TextOverflow.ellipsis,
                ),
              Semantics(
                header: true,
                child: AppText.headline(
                  title,
                  color: ink,
                  maxLines: context.largeText ? 5 : 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xl,
          AppSpacing.page,
          AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.xl),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
