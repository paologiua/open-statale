import 'package:flutter/widgets.dart';

import '../icons/app_icons.dart';
import 'state_message.dart';

/// Shown when a list has nothing in it.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = AppIcons.empty,
  });

  final String title;
  final String? message;
  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      StateMessage(icon: icon, title: title, message: message);
}
