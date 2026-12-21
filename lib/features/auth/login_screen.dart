import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/auth/widgets/login_form.dart';
import 'package:open_statale/features/auth/widgets/login_hero.dart';

/// Blue hero with the greeting on top, and the form on a rounded panel that
/// overlaps it. With the keyboard open the hero shrinks to the logo.
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  /// How much the form panel overlaps the hero.
  static const _overlap = AppSpacing.xl;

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
      // White status bar icons over the blue hero.
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: const Color(0x00000000),
      ),
      child: ColoredBox(
        color: colors.card,
        // A Column, not slivers: later children paint on top, so the panel
        // can overlap the hero. The page background is the panel colour, so
        // the panel does not need to fill the remaining height.
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LoginHero(compact: keyboardOpen),
              Transform.translate(
                offset: const Offset(0, -_overlap),
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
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
                          onSubmit: (email, password, {required remember}) =>
                              ref
                                  .read(authControllerProvider.notifier)
                                  .login(email, password, remember: remember),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
