import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../theme/app_theme.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_spacing.dart';
import 'section_header.dart';

/// A panel that rises from the bottom, with the same shape as the panel of the
/// pages: [title], then what [builder] makes, which scrolls if it is tall. A
/// tap outside or a drag down closes it.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => showFSheet<T>(
  context: context,
  side: FLayout.btt,
  mainAxisMaxRatio: 0.8,
  barrierLabel: 'Chiudi',
  builder: (context) => Semantics(
    scopesRoute: true,
    namesRoute: true,
    explicitChildNodes: true,
    label: title,
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.xl),
        ),
      ),
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: SectionHeader(title),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: builder(context),
            ),
          ),
        ],
      ),
    ),
  ),
);
