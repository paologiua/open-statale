import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/list_skeleton.dart';
import 'package:open_statale/features/shared/student_data_view.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

/// Tuition fees of the current academic year: what is paid and what is due.
class FeesScreen extends ConsumerWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fees = ref.watch(studentControllerProvider).value?.fees;
    return AppScaffold(
      header: const AppDetailHeader(title: 'Tasse'),
      body: StudentDataView(
        loading: (_) => const ListSkeleton(),
        builder: (context, student) => _content(context, ref, student.fees),
      ),
      // The one primary action, fixed at the bottom, only when something is
      // due.
      footer: fees != null && fees.toPay > 0
          ? _PayBar(fees: fees, onPay: () => _openPayments(context, ref))
          : null,
    );
  }

  static void _openPayments(BuildContext context, WidgetRef ref) =>
      ref.read(unimiWebOpenerProvider).open(context, UnimiWebPage.payments);

  Widget _content(BuildContext context, WidgetRef ref, Fees fees) {
    if (fees.items.isEmpty) {
      return const EmptyState(
        icon: AppIcons.fees,
        title: 'Nessuna tassa',
        message: "Non ci sono pagamenti per quest'anno accademico.",
      );
    }

    final colors = context.colors;
    final due = fees.toPay > 0;
    final tint = due ? colors.amber : colors.emerald;
    final deadline = fees.nextDeadline;
    return StudentRefresh(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: listPagePadding,
        children: [
          Appear(
            child: AppCard(
              tint: tint,
              child: MergeSemantics(
                child: Row(
                  children: [
                    AppIcon(AppIcons.fees, color: tint.foreground),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            due
                                ? 'Da pagare: ${formatEuro(fees.toPay)}'
                                : 'Tutto pagato',
                            variant: AppTextVariant.bodyStrong,
                            color: tint.foreground,
                          ),
                          if (due && deadline.isNotEmpty)
                            AppText(
                              'Scadenza $deadline',
                              variant: AppTextVariant.bodySmall,
                              color: tint.foreground,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Appear(
            index: 1,
            child: AppTileGroup(
              label: fees.academicYear.isEmpty
                  ? 'Pagamenti'
                  : 'Anno accademico ${fees.academicYear}',
              children: [for (final fee in fees.items) _FeeTile(fee: fee)],
            ),
          ),
          if (fees.messages.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            Appear(
              index: 2,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, message) in fees.messages.indexed) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      AppText(
                        message,
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          // Nothing to pay: the payments stay at hand, as a secondary action.
          if (!due) ...[
            const SizedBox(height: AppSpacing.xl),
            Appear(
              index: 3,
              child: AppButton(
                label: 'Vedi i pagamenti',
                icon: AppIcons.link,
                variant: AppButtonVariant.outline,
                onPress: () => _openPayments(context, ref),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Paga 200 €", above the home indicator.
class _PayBar extends StatelessWidget {
  const _PayBar({required this.fees, required this.onPay});

  final Fees fees;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.page,
            AppSpacing.md,
          ),
          child: AppButton(
            label: 'Paga ${formatEuro(fees.toPay)}',
            icon: AppIcons.link,
            onPress: onPay,
          ),
        ),
      ),
    );
  }
}

class _FeeTile extends AppTile {
  _FeeTile({required Fee fee})
    : super(
        title: titleCase(fee.reason),
        subtitle: [
          if (fee.installment.isNotEmpty) 'Rata ${fee.installment}',
          if (fee.isPaid)
            fee.paymentDate.isEmpty ? 'Pagata' : 'Pagata il ${fee.paymentDate}'
          else
            'Da pagare',
        ].join(' · '),
        trailing: Builder(
          builder: (context) => AppBadge(
            label: formatEuro(fee.isPaid ? fee.due : fee.toPay),
            tint: fee.isPaid ? context.colors.emerald : context.colors.amber,
          ),
        ),
        showChevron: false,
      );
}
