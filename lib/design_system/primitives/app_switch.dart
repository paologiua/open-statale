import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// An on/off switch.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChange,
    required this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChange;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) =>
      FSwitch(value: value, onChange: onChange, semanticsLabel: semanticLabel);
}
