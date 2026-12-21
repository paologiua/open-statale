import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// One destination of [AppBottomNav].
class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;

  /// Shown when the destination is selected (the `_fill` Remix variant).
  final IconData activeIcon;
}

/// Bottom navigation bar with at most five destinations.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.index,
    required this.onChange,
  }) : assert(items.length <= 5);

  final List<AppNavItem> items;
  final int index;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) => FBottomNavigationBar(
    index: index,
    onChange: onChange,
    safeAreaBottom: true,
    children: [
      for (final (i, item) in items.indexed)
        FBottomNavigationBarItem(
          icon: Icon(i == index ? item.activeIcon : item.icon),
          label: Text(item.label),
        ),
    ],
  );
}
