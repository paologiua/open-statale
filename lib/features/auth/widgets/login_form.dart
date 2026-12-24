import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/app_lock_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/lock/unlock_method_look.dart';
import 'package:open_statale/models/student_email.dart';

/// The student's name in the address and the password, with inline validation, the login button and a hint.
class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key, required this.loading, required this.onSubmit});

  final bool loading;
  final void Function(String email, String password, {required bool remember})
  onSubmit;

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _toggleRemember() => setState(() => _remember = !_remember);

  void _submit() {
    if (widget.loading || !_formKey.currentState!.validate()) return;
    TextInput.finishAutofillContext();
    widget.onSubmit(
      studentEmail(_email.text)!,
      _password.text,
      remember: _remember,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lock = ref.watch(appLockSettingProvider).value;
    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppText.title('Accedi a openStatale'),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              controller: _email,
              label: 'Email di Ateneo',
              hint: 'nome.cognome',
              suffix: '@$studentDomain',
              inputFormatters: const [StudentEmailFormatter()],
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email,
              ],
              enabled: !widget.loading,
              validator: (value) => studentEmailError(value ?? ''),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField.password(
              controller: _password,
              label: 'Password',
              enabled: !widget.loading,
              onSubmit: (_) => _submit(),
              validator: (value) => 8 <= (value?.length ?? 0)
                  ? null
                  : 'La password deve avere almeno 8 caratteri.',
            ),
            const SizedBox(height: AppSpacing.sm),
            // The whole row toggles, not only the switch: a larger target.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.loading ? null : _toggleRemember,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: MergeSemantics(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppText(
                              'Resta connesso',
                              variant: AppTextVariant.bodySmall,
                            ),
                            if (lock != null && lock.enabled)
                              AppText(
                                'Per entrare userai ${lock.method.label}',
                                variant: AppTextVariant.bodySmall,
                                tone: AppTextTone.muted,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      AppSwitch(
                        value: _remember,
                        semanticLabel: 'Resta connesso',
                        onChange: widget.loading
                            ? null
                            : (value) => setState(() => _remember = value),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Accedi',
              loading: widget.loading,
              onPress: _submit,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIcon(AppIcons.lock, size: 16, color: colors.mutedForeground),
                const SizedBox(width: AppSpacing.sm),
                const Expanded(
                  child: AppText(
                    'Le credenziali vanno solo al login di Ateneo (cas.unimi.it).',
                    variant: AppTextVariant.bodySmall,
                    tone: AppTextTone.muted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
