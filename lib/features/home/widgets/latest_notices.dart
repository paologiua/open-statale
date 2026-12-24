import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/notices/notice_card.dart';
import 'package:open_statale/models/notice.dart';

/// The first notices of the list, whole. The heading opens all of them.
class LatestNotices extends StatelessWidget {
  const LatestNotices({super.key, required this.notices, required this.onOpen});

  /// Not empty.
  final List<Notice> notices;
  final VoidCallback onOpen;

  static const _max = 2;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader('Ultimi avvisi', onPress: onOpen),
      const SizedBox(height: AppSpacing.sm),
      for (final (i, notice) in notices.take(_max).indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.md),
        NoticeCard(notice: notice),
      ],
    ],
  );
}
