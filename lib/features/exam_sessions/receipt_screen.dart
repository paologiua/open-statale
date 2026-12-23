import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/models/confirmed_registration.dart';
import 'package:open_statale/services/file_sharer.dart';

/// The PDF receipt of a registration, downloaded with the app's session
/// (the site doesn't serve it without one) and shown in the app, with a
/// button to save or share it. Opened with the [ConfirmedRegistration] as
/// route argument.
class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registration =
        ModalRoute.of(context)!.settings.arguments! as ConfirmedRegistration;
    final provider = registrationReceiptProvider(
      registration.code,
      registration.date,
    );
    final name =
        'Ricevuta ${courseTitle(registration.course)} '
        '${registration.date.replaceAll('/', '-')}.pdf';
    return AppScaffold(
      header: AppDetailHeader(title: courseTitle(registration.course)),
      body: AsyncValueView(
        value: ref.watch(provider),
        loading: (_) => const Center(
          child: AppSpinner(semanticLabel: 'Scarico la ricevuta'),
        ),
        onRetry: () => ref.invalidate(provider),
        data: (context, bytes) => Column(
          children: [
            Expanded(child: PdfViewer.data(bytes, sourceName: name)),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: Builder(
                  builder: (context) => AppButton(
                    label: 'Salva o condividi',
                    icon: AppIcons.share,
                    onPress: () => _share(context, ref, bytes, name),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _share(
    BuildContext context,
    WidgetRef ref,
    Uint8List bytes,
    String name,
  ) async {
    // The share sheet points at the button on iPad.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      await ref
          .read(fileSharerProvider)
          .sharePdf(bytes, name: name, origin: origin);
    } catch (_) {
      if (context.mounted) {
        await showAppDialog(
          context: context,
          icon: AppIcons.error,
          title: 'Impossibile condividere la ricevuta',
          message: 'Riprova tra qualche istante.',
        );
      }
    }
  }
}
