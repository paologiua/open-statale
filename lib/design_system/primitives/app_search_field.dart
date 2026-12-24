import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../icons/app_icons.dart';

/// A search box: its label, a magnifier and the text as it is typed.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.label,
    required this.onChange,
    this.hint,
    this.showLabel = true,
  });

  final String label;
  final String? hint;

  /// When false only screen readers have it: the [hint] must say the same.
  final bool showLabel;
  final ValueChanged<String> onChange;

  @override
  Widget build(BuildContext context) => showLabel
      ? _field()
      : MergeSemantics(
          child: Semantics(label: label, child: _field()),
        );

  Widget _field() => FTextField(
    control: .managed(onChange: (value) => onChange(value.text)),
    label: showLabel ? Text(label) : null,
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
