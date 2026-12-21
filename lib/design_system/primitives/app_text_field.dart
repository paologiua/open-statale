import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// A text field with a visible label and its error right below it.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onSubmit,
    this.enabled = true,
  }) : password = false;

  /// A password field, with the show/hide toggle.
  const AppTextField.password({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.validator,
    this.textInputAction = TextInputAction.done,
    this.onSubmit,
    this.enabled = true,
  }) : password = true,
       keyboardType = TextInputType.visiblePassword,
       autofillHints = const [AutofillHints.password];

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmit;
  final bool enabled;
  final bool password;

  @override
  Widget build(BuildContext context) {
    if (password) {
      return FTextFormField.password(
        control: .managed(controller: controller),
        label: Text(label),
        hint: hint,
        validator: validator,
        textInputAction: textInputAction,
        onSubmit: onSubmit,
        enabled: enabled,
        autovalidateMode: AutovalidateMode.onUserInteraction,
      );
    }
    return FTextFormField(
      control: .managed(controller: controller),
      label: Text(label),
      hint: hint,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      autocorrect: false,
      onSubmit: onSubmit,
      enabled: enabled,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }
}
