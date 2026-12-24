import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:open_statale/services/theme_mode_store.dart';

/// The theme of the app: the system's, or always light or dark. It stays on
/// the device after a logout, like the starred libraries.
class ThemeModeController extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() => ref.read(themeModeStoreProvider).load();

  Future<void> choose(ThemeMode mode) async {
    state = AsyncData(mode);
    await ref.read(themeModeStoreProvider).save(mode);
  }
}

final themeModeProvider = AsyncNotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
