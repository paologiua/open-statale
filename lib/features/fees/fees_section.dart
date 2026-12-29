import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/portal_gap.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

/// Tuition fees of the current academic year, a section of the profile: the
/// receipt of what is due, or that all is paid, then every payment. Or that the
/// portal doesn't show them.
class FeesSection extends ConsumerWidget {
  const FeesSection({super.key, required this.fees});

  final Fees fees;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void openPayments() =>
        ref.read(unimiWebOpenerProvider).open(context, UnimiWebPage.payments);
    if (!fees.available) {
      return PortalGap(
        title: 'Tasse non disponibili',
        message:
            "Il portale dell'Ateneo non le mostra in questo momento. "
            'Potresti averne da pagare: controlla sul sito.',
        onOpenSite: openPayments,
      );
    }
    if (fees.items.isEmpty) {
      return const EmptyState(
        title: 'Nessuna tassa',
        message: "Non ci sono pagamenti per quest'anno accademico.",
      );
    }
    final due = fees.toPay > 0;

    final sections = [
      if (due) _Receipt(fees: fees, onPay: openPayments) else const _AllPaid(),
      AppTileGroup(
        label: fees.academicYear.isEmpty
            ? 'Pagamenti'
            : 'Anno accademico ${fees.academicYear}',
        children: [for (final fee in fees.items) _FeeTile(fee: fee)],
      ),
      if (fees.messages.isNotEmpty) _Messages(fees.messages),
      // Nothing to pay: the payments stay at hand, as a secondary action.
      if (!due)
        AppButton(
          label: 'Vedi i pagamenti',
          icon: AppIcons.link,
          variant: AppButtonVariant.outline,
          onPress: openPayments,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, section) in sections.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xl),
          Appear(index: i, child: section),
        ],
      ],
    );
  }
}

/// What is due, as a receipt with its total and the way to pay it.
class _Receipt extends StatelessWidget {
  const _Receipt({required this.fees, required this.onPay});

  final Fees fees;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final tint = context.colors.sun;
    final due = fees.items.where((f) => !f.isPaid).toList();
    final deadline = fees.nextDeadline;
    return TicketCard(
      tint: tint,
      top: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText.title(due.length == 1 ? 'Prossima rata' : 'Da pagare'),
          if (due.length == 1) ...[
            TicketRow('Voce', sentenceCase(due.single.reason), tint: tint),
            if (due.single.installment.isNotEmpty)
              TicketRow('Rata', due.single.installment, tint: tint),
          ] else
            for (final fee in due) _DueRow(fee: fee, tint: tint),
          if (deadline.isNotEmpty) TicketRow('Scadenza', deadline, tint: tint),
        ],
      ),
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TicketTotal('Totale', formatEuro(fees.toPay)),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Paga', icon: AppIcons.link, onPress: onPay),
        ],
      ),
    );
  }
}

/// One of several payments due: here the names are long and the amounts
/// short.
class _DueRow extends StatelessWidget {
  const _DueRow({required this.fee, required this.tint});

  final Fee fee;
  final AppTint tint;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: AppText(
              [
                sentenceCase(fee.reason),
                if (fee.installment.isNotEmpty) 'rata ${fee.installment}',
              ].join(', '),
              variant: AppTextVariant.bodySmall,
              color: tint.foreground,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          AppText(formatEuro(fee.toPay), variant: AppTextVariant.bodyStrong),
        ],
      ),
    ),
  );
}

class _AllPaid extends StatelessWidget {
  const _AllPaid();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard.solid(
      color: colors.artMint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.headline('Tutto pagato', color: colors.ink),
          AppText(
            'Nessuna rata in scadenza. Ora puoi rilassarti.',
            color: colors.ink,
          ),
          const SizedBox(height: AppSpacing.md),
          const Align(
            alignment: Alignment.centerRight,
            child: AppIllustration(
              AppDrawing.chilling,
              width: 188,
              height: 120,
            ),
          ),
        ],
      ),
    );
  }
}

/// Notes from the office, e.g. when the next installment can be paid.
class _Messages extends StatelessWidget {
  const _Messages(this.messages);

  final List<String> messages;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, message) in messages.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          AppText(
            sentenceCase(message),
            variant: AppTextVariant.bodySmall,
            tone: AppTextTone.muted,
          ),
        ],
      ],
    ),
  );
}

class _FeeTile extends AppTile {
  _FeeTile({required Fee fee})
    : super(
        title: sentenceCase(fee.reason),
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
            tint: fee.isPaid ? context.colors.mint : context.colors.sun,
          ),
        ),
        showChevron: false,
      );
}
