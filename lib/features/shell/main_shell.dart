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

  void _open(int index) => setState(() {
    _index = index;
    _visited.add(index);
  });

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    ref.listen(authControllerProvider, (_, next) {
      // Start again from the Home tab after a logout.
      if (next.value == AuthStatus.loggedOut) {
        setState(() {
          _index = 0;
          _visited
            ..clear()
            ..add(0);
        });
      }
    });

    if (auth.value == AuthStatus.loggedIn) {
      return AppScaffold(
        // Home and Career draw their own band under the status bar.
        header: switch (_index) {
          0 || 2 => null,
          1 => AppHeader(
            title: 'Lezioni',
            actions: [
              AppIconButton(
                icon: AppIcons.settings,
                semanticLabel: 'Scegli i corsi',
                onPress: () =>
                    Navigator.of(context).pushNamed('/timetable-courses'),
              ),
            ],
          ),
          _ => const AppHeader(title: 'Biblioteche'),
        },
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              onOpenTimetable: () => _open(1),
              onOpenCareer: () => _open(2),
            ),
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

    return const LoginScreen();
  }
}
