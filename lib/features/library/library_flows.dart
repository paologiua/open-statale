import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/library_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/services/recaptcha_solver.dart';

/// Books [slot] after asking to confirm it and solving the portal's
/// reCAPTCHA, then opens the booking with its QR code. [onConfirmed] runs
/// once the student has said yes.
Future<void> bookSlot(
  BuildContext context,
  WidgetRef ref,
  LibrarySlot slot, {
  VoidCallback? onConfirmed,
}) async {
  final confirmed = await showAppConfirmDialog(
    context: context,
    icon: AppIcons.seat,
    title: 'Prenoti un posto?',
    message: [
      slot.room.name,
      formatLongDay(slot.start),
      formatTimeRange(slot.start, slot.end),
    ].join('\n'),
    confirmLabel: 'Prenota',
  );
  if (!confirmed || !context.mounted) return;
  onConfirmed?.call();
  await _withCaptcha(
    context,
    ref,
    (token) => ref
        .read(libraryActionsProvider.notifier)
        .book(slot, recaptchaToken: token),
  );
}

/// Generates a QR access pass for today, then shows it.
Future<void> createAccessPass(
  BuildContext context,
  WidgetRef ref,
  LibraryRoom pass,
) => _withCaptcha(
  context,
  ref,
  (token) => ref
      .read(libraryActionsProvider.notifier)
      .createAccessPass(pass, recaptchaToken: token),
);

Future<void> _withCaptcha(
  BuildContext context,
  WidgetRef ref,
  Future<LibraryReservation> Function(String token) action,
) async {
  final token = await ref.read(recaptchaSolverProvider).solve(context);
  if (token == null || !context.mounted) return;
  try {
    final booking = await action(token);
    if (context.mounted) {
      await Navigator.of(context)
          .pushNamed('/library-reservation', arguments: booking);
    }
  } on SessionExpiredException {
    // The app is already going back to the login.
  } catch (error) {
    if (context.mounted) await showLibraryError(context, error);
  }
}

/// Explains why the portal refused a request.
Future<void> showLibraryError(BuildContext context, Object error) =>
    showAppDialog(
      context: context,
      icon: AppIcons.error,
      title: 'Operazione non riuscita',
      message: error is LibraryBookingException
          ? error.message
          : 'Il portale delle biblioteche non risponde. Riprova tra qualche '
                'istante.',
    );

/// A button that shows a spinner while [onPress] runs.
class BusyButton extends StatefulWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.onPress,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.lg,
    this.expand = true,
  });

  final String label;
  final Future<void> Function() onPress;
  final IconData? icon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool expand;

  @override
  State<BusyButton> createState() => _BusyButtonState();
}

class _BusyButtonState extends State<BusyButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => AppButton(
    label: widget.label,
    icon: widget.icon,
    variant: widget.variant,
    size: widget.size,
    expand: widget.expand,
    loading: _busy,
    onPress: _busy
        ? null
        : () async {
            setState(() => _busy = true);
            try {
              await widget.onPress();
            } finally {
              if (mounted) setState(() => _busy = false);
            }
          },
  );
}
