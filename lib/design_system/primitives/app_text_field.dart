import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import 'app_text.dart';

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
    this.suffix,
    this.inputFormatters,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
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
       minLines = null,
       maxLines = 1,
       maxLength = null,
       suffix = null,
       inputFormatters = null,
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

  /// Fixed text after what is typed, such as the domain of an address. With
  /// large text it goes below the field, to leave room for typing.
  final String? suffix;
  final List<TextInputFormatter>? inputFormatters;

  /// More than one line makes a text to write freely, with autocorrect.
  final int? minLines;
  final int maxLines;

  /// At most this many characters can be typed.
  final int? maxLength;

  bool get _multiline => maxLines != 1;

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
    final suffix = this.suffix;
    final below = context.largeText;
    return FTextFormField(
      control: .managed(controller: controller),
      label: Text(label),
      hint: hint,
      description: suffix != null && below ? Text(suffix) : null,
      suffixBuilder: suffix == null || below
          ? null
          : (context, style, variants) => Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.xs,
                end: AppSpacing.md,
              ),
              child: AppText(
                suffix,
                variant: AppTextVariant.bodySmall,
                tone: AppTextTone.muted,
              ),
            ),
      inputFormatters: inputFormatters,
      validator: validator,
      keyboardType:
          keyboardType ?? (_multiline ? TextInputType.multiline : null),
      textInputAction: _multiline ? TextInputAction.newline : textInputAction,
      autofillHints: autofillHints,
      autocorrect: _multiline,
      enableSuggestions: _multiline,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      onSubmit: onSubmit,
      enabled: enabled,
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }
}
