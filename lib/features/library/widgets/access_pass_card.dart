import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_flows.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/models/library.dart';

/// The pass for today as a ticket: generates it for whoever has no Carta La
/// Statale, or opens the one already valid.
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
    final tint = context.colors.violet;
    return TicketCard(
      tint: tint,
      compact: true,
      top: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.caption(
                  'Senza Carta La Statale',
                  color: tint.foreground,
                ),
                const SizedBox(height: 2),
                Semantics(
                  header: true,
                  child: AppText.title(
                    valid == null ? 'Pass per oggi' : 'Pass di oggi',
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText(
                  valid == null
                      ? 'Un QR code da mostrare all\'ingresso nelle sale ad '
                            'accesso libero'
                      : 'Valido fino alle ${formatTime(valid.end)}',
                  variant: AppTextVariant.bodySmall,
                  color: tint.foreground,
                ),
              ],
            ),
          ),
          // Only a drawing: large text needs its room.
          if (!context.largeText) ...[
            const SizedBox(width: AppSpacing.lg),
            _PassStamp(tint: tint, ready: valid != null),
          ],
        ],
      ),
      bottom: valid == null
          ? BusyButton(
              label: 'Genera QR code',
              icon: AppIcons.qrCode,
              onPress: () => createAccessPass(context, ref, pass),
            )
          : AppButton(
              label: 'Mostra il QR code',
              icon: AppIcons.qrCode,
              onPress: () =>
                  Navigator.of(context)
                      .pushNamed('/library-reservation', arguments: valid),
            ),
    );
  }
}

/// Where the QR code goes on the pass: dashed until it is [ready].
class _PassStamp extends StatelessWidget {
  const _PassStamp({required this.tint, required this.ready});

  final AppTint tint;
  final bool ready;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: AppOutline(
      color: Color.lerp(tint.background, tint.foreground, 0.3)!,
      dashed: !ready,
    ),
    child: SizedBox.square(
      dimension: 72,
      child: Center(
        child: AppIcon(AppIcons.qrCode, size: 36, color: tint.foreground),
      ),
    ),
  );
}

/// A tinted card with its [icon] next to the [title].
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
            AppIcon(icon, size: 28, color: tint.foreground),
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
