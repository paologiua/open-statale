import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Page frame: optional header and footer around the content.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.header,
    this.footer,
    this.padBody = false,
  });

  final Widget body;
  final Widget? header;
  final Widget? footer;

  /// Whether forui's default page padding is applied. Our pages handle their
  /// own padding so that lists can scroll edge to edge.
  final bool padBody;

  @override
  Widget build(BuildContext context) =>
      FScaffold(header: header, footer: footer, childPad: padBody, child: body);
}
