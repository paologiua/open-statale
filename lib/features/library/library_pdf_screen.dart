import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/services/file_sharer.dart';

/// The PDF of a library booking, shown in the app with a button to save or
/// share it. Opened with the [LibraryReservation] as route argument.
class LibraryPdfScreen extends ConsumerWidget {
  const LibraryPdfScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reservation =
        ModalRoute.of(context)!.settings.arguments! as LibraryReservation;
    final provider = libraryReservationPdfProvider(reservation);
    final name = 'Prenotazione biblioteca ${reservation.code}.pdf';
    return AppScaffold(
      header: BandHeader(
        color: context.colors.artSky,
        title: 'PDF della prenotazione',
      ),
      body: AsyncValueView(
        value: ref.watch(provider),
        loading: (_) =>
            const Center(child: AppSpinner(semanticLabel: 'Scarico il PDF')),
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
          title: 'Impossibile condividere il PDF',
          message: 'Riprova tra qualche istante.',
        );
      }
    }
  }
}
