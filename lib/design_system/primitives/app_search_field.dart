import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../icons/app_icons.dart';

/// A search box: a visible label, a magnifier and the text as it is typed.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.label,
    required this.onChange,
    this.hint,
  });

  final String label;
  final String? hint;
  final ValueChanged<String> onChange;

  @override
  Widget build(BuildContext context) => FTextField(
    control: .managed(onChange: (value) => onChange(value.text)),
    label: Text(label),
    hint: hint,
    autocorrect: false,
    textInputAction: TextInputAction.search,
    prefixBuilder: (context, style, variants) => FTextField.prefixIconBuilder(
      context,
      style,
      variants,
      const Icon(AppIcons.search),
    ),
  );
}
