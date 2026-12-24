import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:open_statale/services/theme_mode_store.dart';

/// Keeps the chosen theme in memory.
class FakeThemeModeStore implements ThemeModeStore {
  FakeThemeModeStore([this.saved = ThemeMode.system]);

  ThemeMode saved;

  @override
  Future<ThemeMode> load() async => saved;

  @override
  Future<void> save(ThemeMode mode) async => saved = mode;
}
