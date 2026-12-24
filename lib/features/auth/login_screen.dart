import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/auth/widgets/login_form.dart';
import 'package:open_statale/features/shared/made_with_love.dart';
import 'package:open_statale/models/student_email.dart';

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
      NotAStudentException() => ('Solo per studenti', studentsOnlyMessage),
      UnexpectedLoginException() => (
        'Accesso non riuscito',
        'Il login di Ateneo ha risposto in modo inatteso. Riprova, o prova ad '
            'accedere a unimia dal browser.',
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
            drawingWidth: 0.46,
            clearWidth: 0.4,
            clearHeight: 0,
            compact: keyboardOpen,
            action: const Padding(
              padding: EdgeInsets.only(top: 6),
              child: AppLogo(height: 34),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LoginForm(
                          loading: loading,
                          onSubmit: (email, password, {required remember}) =>
                              ref
                                  .read(authControllerProvider.notifier)
                                  .login(email, password, remember: remember),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        const MadeWithLove(),
                      ],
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
