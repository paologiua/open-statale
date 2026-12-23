import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/auth/widgets/login_form.dart';

/// The greeting on a yellow band, and the form on the panel below it. With
/// the keyboard open the band shrinks to the title and the logo.
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  void _showError(BuildContext context, Object error) {
    final (title, message) = switch (error) {
      InvalidCredentialsException(:final title, :final message) => (
        title,
        message,
      ),
      _ => (
        'Errore di connessione',
        'Impossibile raggiungere unimia. Controlla la connessione e riprova.',
      ),
    };
    showAppDialog(
      context: context,
      title: title,
      message: message,
      icon: AppIcons.error,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authControllerProvider, (_, next) {
      if (next is AsyncError && !next.isLoading) {
        _showError(context, next.error!);
      }
    });
    final loading = ref.watch(authControllerProvider).isLoading;
    final colors = context.colors;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Dark status bar icons over the yellow band, in both themes.
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0x00000000),
      ),
      child: ColoredBox(
        color: colors.background,
        child: SingleChildScrollView(
          child: IllustratedHero(
            title: 'Ciao!',
            message:
                'Accedi con le credenziali di Ateneo per vedere carriera, '
                'esami e piano di studi.',
            drawing: AppDrawing.strolling,
            drawingWidth: 0.54,
            clearWidth: 0.1,
            clearHeight: 0.62,
            compact: keyboardOpen,
            action: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: AppLogo(height: 24, color: colors.ink),
            ),
            panel: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xxl,
                AppSpacing.page,
                AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Appear(
                    index: 1,
                    child: LoginForm(
                      loading: loading,
                      onSubmit: (email, password, {required remember}) => ref
                          .read(authControllerProvider.notifier)
                          .login(email, password, remember: remember),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
