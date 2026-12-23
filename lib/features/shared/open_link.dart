import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/services/link_opener.dart';

/// Opens [url] outside the app, or says it can't be opened.
Future<void> openLink(BuildContext context, WidgetRef ref, String url) async {
  final opened = await ref.read(linkOpenerProvider).open(url);
  if (context.mounted) await _checkOpened(context, opened, url);
}

/// Opens the student's mailbox, in the Outlook app when installed, or says
/// it can't be opened.
Future<void> openMailbox(BuildContext context, WidgetRef ref) async {
  // The same address unimia links to.
  const url = 'https://outlook.office.com/';
  final opened = await ref.read(linkOpenerProvider).openOutlook(url);
  if (context.mounted) await _checkOpened(context, opened, url);
}

Future<void> _checkOpened(BuildContext context, bool opened, String url) async {
  if (!opened) {
    await showAppDialog(
      context: context,
      icon: AppIcons.error,
      title: 'Impossibile aprire il link',
      message: url,
    );
  }
}
