import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

/// Keeps the theme the student chose, on the device. Replaceable in tests.
abstract interface class ThemeModeStore {
  /// [ThemeMode.system] when nothing was chosen.
  Future<ThemeMode> load();
  Future<void> save(ThemeMode mode);
}

class HiveThemeModeStore implements ThemeModeStore {
  const HiveThemeModeStore();

  static const _box = 'app_data';
  static const _key = 'theme_mode';

  @override
  Future<ThemeMode> load() async {
    final value = (await Hive.openBox(_box)).get(_key);
    return ThemeMode.values.asNameMap()[value] ?? ThemeMode.system;
  }

  @override
  Future<void> save(ThemeMode mode) async =>
      (await Hive.openBox(_box)).put(_key, mode.name);
}

// Declared by hand like favoriteLibrariesStoreProvider.
final themeModeStoreProvider = Provider<ThemeModeStore>(
  (ref) => const HiveThemeModeStore(),
);
