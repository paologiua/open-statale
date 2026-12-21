import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/notice_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/models/notice.dart';
import 'package:open_statale/services/link_opener.dart';

/// A notice in full: its text, downloaded from its page on www.unimi.it when
/// it has one, and its links and attachments. Opened with the [Notice] as
/// route argument.
class NoticeDetailScreen extends ConsumerWidget {
  const NoticeDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ModalRoute.of(context)!.settings.arguments! as Notice;
    const header = AppDetailHeader(title: 'Avviso');
    if (notice.url.isEmpty) {
      return AppScaffold(
        header: header,
        body: _NoticeBody(notice: notice),
      );
    }

    final provider = noticeDetailProvider(notice.url);
    return AppScaffold(
      header: header,
      body: AsyncValueView(
        value: ref.watch(provider),
        loading: (_) => const _DetailSkeleton(),
        onRetry: () => ref.invalidate(provider),
        data: (context, detail) => _NoticeBody(notice: notice, detail: detail),
      ),
    );
  }
}

class _NoticeBody extends ConsumerWidget {
  const _NoticeBody({required this.notice, this.detail});

  final Notice notice;

  /// The notice's own page, null if it has none.
  final NoticeDetail? detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = this.detail;
    final title = detail != null && detail.title.isNotEmpty
        ? detail.title
        : notice.title;
    final date = detail != null && detail.date.isNotEmpty
        ? detail.date
        : notice.date;
    // The summary is better than nothing if the page has no body.
    final paragraphs = detail != null && detail.paragraphs.isNotEmpty
        ? detail.paragraphs
        : [if (notice.body.isNotEmpty) notice.body];
    final links = _merge(detail?.links ?? const [], notice.links);

    return ListView(
      padding: listPagePadding,
      children: [
        Appear(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (date.isNotEmpty) ...[
                AppText.caption(date),
                const SizedBox(height: AppSpacing.xs),
              ],
              AppText.headline(title),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final (i, paragraph) in paragraphs.indexed)
          Appear(
            index: i + 1,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppText(paragraph),
            ),
          ),
        if (links.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Appear(
            index: paragraphs.length + 1,
            child: AppTileGroup(
              label: 'Link e allegati',
              children: [
                for (final link in links)
                  AppTile(
                    leading: AppIcon(
                      link.isPdf ? AppIcons.pdf : AppIcons.link,
                      color: context.colors.primaryText,
                    ),
                    title: link.label,
                    subtitle: link.isPdf
                        ? 'Documento PDF'
                        : Uri.tryParse(link.url)?.host ?? link.url,
                    onPress: () => _open(context, ref, link),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    NoticeLink link,
  ) async {
    final opened = await ref.read(linkOpenerProvider).open(link.url);
    if (!opened && context.mounted) {
      await showAppDialog(
        context: context,
        icon: AppIcons.error,
        title: 'Impossibile aprire il link',
        message: link.url,
      );
    }
  }

  /// The page's links first, then the card's ones it doesn't already have.
  static List<NoticeLink> _merge(List<NoticeLink> a, List<NoticeLink> b) {
    final seen = <String>{};
    return [
      for (final link in [...a, ...b])
        if (seen.add(link.url)) link,
    ];
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: listPagePadding,
    children: const [
      AppSkeleton(width: 140, height: 14),
      SizedBox(height: AppSpacing.sm),
      AppSkeleton(height: 56, radius: AppRadii.md),
      SizedBox(height: AppSpacing.lg),
      AppSkeleton(height: 200, radius: AppRadii.lg),
    ],
  );
}
