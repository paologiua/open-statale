import 'package:flutter/widgets.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/notices/notice_card.dart';
import 'package:open_statale/models/notice.dart';

/// Notices from the university ("Avvisi - studenti"). A section of Home.
class NoticesSection extends StatelessWidget {
  const NoticesSection({super.key, required this.notices});

  final List<Notice> notices;

  @override
  Widget build(BuildContext context) {
    if (notices.isEmpty) {
      return const EmptyState(
        title: 'Nessun avviso',
        message: 'Non ci sono avvisi per te in questo momento.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, notice) in notices.indexed)
          Appear(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: NoticeCard(notice: notice),
            ),
          ),
      ],
    );
  }
}
