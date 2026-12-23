import 'package:flutter/widgets.dart';

import 'state_message.dart';

/// Shown when a list has nothing in it.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.message});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) =>
      StateMessage(title: title, message: message);
}
