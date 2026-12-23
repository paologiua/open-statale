import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import '../theme/app_theme.dart';
import '../primitives/app_illustration.dart';
import 'state_message.dart';

/// Shown when data could not be loaded, with a retry button.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.title = 'Ops, qualcosa è andato storto',
    this.message = 'Impossibile caricare i dati da unimia. Controlla la connessione e riprova.',
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StateMessage(
    drawing: AppDrawing.clumsy,
    surface: context.colors.artPeach,
    title: title,
    message: message,
    actionLabel: 'Riprova',
    actionIcon: AppIcons.refresh,
    onAction: onRetry,
  );
}
