import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/auth/login_screen.dart';
import 'package:open_statale/features/career/career_screen.dart';
import 'package:open_statale/features/home/home_screen.dart';
import 'package:open_statale/features/library/library_screen.dart';
import 'package:open_statale/features/timetable/timetable_screen.dart';

/// The logged-in app: four tabs with a bottom bar (the profile opens from
/// the avatar on Home). Shows the login page when there is no session.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;

  /// Tabs opened at least once. The other tabs talk to other portals too, so
  /// they are built only when the user opens them.
  final _visited = <int>{0};

  static const _items = [
    AppNavItem(
      label: 'Home',
      icon: AppIcons.home,
      activeIcon: AppIcons.homeActive,
    ),
    AppNavItem(
      label: 'Lezioni',
      icon: AppIcons.timetable,
      activeIcon: AppIcons.timetableActive,
    ),
    AppNavItem(
      label: 'Carriera',
      icon: AppIcons.career,
      activeIcon: AppIcons.careerActive,
    ),
    AppNavItem(
      label: 'Biblioteche',
      icon: AppIcons.library,
      activeIcon: AppIcons.libraryActive,
    ),
  ];

  ProviderSubscription<AsyncValue<AuthStatus>>? _auth;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // On the container: `ref.listen` is paused while another page covers the
    // shell, and that page is the one to close.
    _auth ??= ProviderScope.containerOf(
      context,
      listen: false,
    ).listen(authControllerProvider, _onAuth);
  }

  @override
  void dispose() {
    _auth?.close();
    super.dispose();
  }

  void _onAuth(AsyncValue<AuthStatus>? previous, AsyncValue<AuthStatus> next) {
    if (!mounted) return;
    final was = previous?.value;
    if (next.value == AuthStatus.loggedOut && was != AuthStatus.loggedOut) {
      // The session ended: nothing may stay over the login. Next time the
      // app starts again from the Home tab.
      Navigator.of(context).popUntil((route) => route.isFirst);
      setState(() {
        _index = 0;
        _visited
          ..clear()
          ..add(0);
      });
    }
    if (next.value == AuthStatus.loggedIn &&
        was == AuthStatus.loggedOut &&
        ref.read(authControllerProvider.notifier).credentialsNotSaved) {
      showAppDialog(
        context: context,
        icon: AppIcons.lock,
        title: 'Password non salvata',
        message:
            'Hai effettuato l\'accesso, ma il dispositivo non ha permesso di '
            'salvare la password. Quando la sessione scade dovrai inserirla '
            'di nuovo.',
      );
    }
  }

  void _open(int index) => setState(() {
    _index = index;
    _visited.add(index);
  });

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    if (auth.value == AuthStatus.loggedIn) {
      return AppScaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(onOpenTimetable: () => _open(1)),
            if (_visited.contains(1))
              const TimetableScreen()
            else
              const SizedBox.shrink(),
            if (_visited.contains(2))
              const CareerScreen()
            else
              const SizedBox.shrink(),
            if (_visited.contains(3))
              const LibraryScreen()
            else
              const SizedBox.shrink(),
          ],
        ),
        footer: AppBottomNav(items: _items, index: _index, onChange: _open),
      );
    }

    if (auth.isLoading && !auth.hasValue) {
      return ColoredBox(
        color: context.colors.background,
        child: const Center(child: AppSpinner()),
      );
    }

    if (auth.hasError && !auth.hasValue) {
      return _SessionNotChecked(
        onRetry: () => ref.invalidate(authControllerProvider),
        onLogin: ref.read(authControllerProvider.notifier).sessionExpired,
      );
    }

    return const LoginScreen();
  }
}

/// The saved session couldn't be checked, as when there is no network: the
/// student may well be logged in, so the login isn't the first choice.
class _SessionNotChecked extends StatelessWidget {
  const _SessionNotChecked({required this.onRetry, required this.onLogin});

  final VoidCallback onRetry;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) => AppScaffold(
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: ErrorState(
                title: 'Non riesco a collegarmi',
                message:
                    'Impossibile raggiungere unimia per controllare '
                    'l\'accesso. Controlla la connessione e riprova.',
                onRetry: onRetry,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: AppButton(
              label: 'Vai al login',
              variant: AppButtonVariant.ghost,
              onPress: onLogin,
            ),
          ),
        ],
      ),
    ),
  );
}
