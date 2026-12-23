import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_flows.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/models/library.dart';

/// Explains free access and generates the QR pass for whoever has no
/// Carta La Statale, or opens the one already valid today.
class AccessPassCard extends ConsumerWidget {
  const AccessPassCard({super.key, required this.pass});

  final LibraryRoom pass;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final valid = ref
        .watch(libraryReservationsProvider)
        .value
        ?.where((r) => r.roomId == pass.id && !r.isOver())
        .firstOrNull;
    return LibraryCard(
      tint: context.colors.sky,
      icon: AppIcons.qrCode,
      title: 'Accesso con QR code',
      children: [
        AppText(
          valid == null
              ? 'Nelle sale ad accesso libero entri con la Carta La Statale. '
                    'Se non ce l\'hai, genera un QR code valido per oggi e '
                    'mostralo all\'ingresso.'
              : 'Hai già il QR code di oggi, valido fino alle '
                    '${formatTime(valid.end)}: mostralo all\'ingresso delle '
                    'sale ad accesso libero.',
        ),
        const SizedBox(height: AppSpacing.lg),
        if (valid == null)
          BusyButton(
            label: 'Genera QR code',
            icon: AppIcons.qrCode,
            variant: AppButtonVariant.outline,
            onPress: () => createAccessPass(context, ref, pass),
          )
        else
          AppButton(
            label: 'Mostra il QR code',
            icon: AppIcons.qrCode,
            onPress: () =>
                Navigator.of(context)
                    .pushNamed('/library-reservation', arguments: valid),
          ),
      ],
    );
  }
}

/// A tinted card with its [icon] on white next to the [title].
class LibraryCard extends StatelessWidget {
  const LibraryCard({
    super.key,
    required this.tint,
    required this.icon,
    required this.title,
    this.children = const [],
  });

  final AppTint tint;
  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    tint: tint,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppIcon.tinted(
              icon,
              tint: AppTint(
                background: context.colors.card,
                foreground: tint.foreground,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: AppText.title(title)),
          ],
        ),
        if (children.isNotEmpty) const SizedBox(height: AppSpacing.md),
        ...children,
      ],
    ),
  );
}

/// The icon and the colour that tell how a room is entered.
(IconData, AppTint) accessLook(BuildContext context, RoomAccess access) {
  final colors = context.colors;
  return switch (access) {
    RoomAccess.booking => (AppIcons.seat, colors.violet),
    RoomAccess.free => (AppIcons.freeAccess, colors.mint),
    RoomAccess.closed => (AppIcons.closed, colors.sun),
  };
}
