import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';

/// Loading placeholder for list pages: a summary card, then a list.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.page,
      AppSpacing.md,
      AppSpacing.page,
      0,
    ),
    children: const [
      AppSkeleton(height: 72, radius: AppRadii.lg),
      SizedBox(height: AppSpacing.xl),
      AppSkeleton(height: 360, radius: AppRadii.lg),
    ],
  );
}

/// Padding of list pages.
const listPagePadding = EdgeInsets.fromLTRB(
  AppSpacing.page,
  AppSpacing.md,
  AppSpacing.page,
  AppSpacing.xxl,
);
