import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/services/app_lock_store.dart';
import 'package:open_statale/services/credential_store.dart';
import 'package:open_statale/services/device_unlocker.dart';

typedef AppLockSetting = ({UnlockMethod method, bool enabled});

/// Whether the app asks for Face ID, or the like, to those who chose "Resta
/// connesso". On by default with biometrics. Null if the device has no lock.
class AppLockSettingController extends AsyncNotifier<AppLockSetting?> {
  @override
  Future<AppLockSetting?> build() async {
    final method = await ref.read(deviceUnlockerProvider).method();
    if (method == null) return null;
    final store = ref.read(appLockStoreProvider);
    var enabled = await store.load();
    if (enabled == null && method != UnlockMethod.passcode) {
      // Written down: after too many wrong faces the device offers only its
      // code, and the lock must not be off for that.
      enabled = true;
      await store.save(true);
    }
    return (method: method, enabled: enabled ?? false);
  }

  /// Asks who is there first, both ways: nobody else may turn it off, and
  /// it is seen to work before it is relied on.
  Future<void> setEnabled(bool enabled) async {
    final setting = state.value;
    if (setting == null || setting.enabled == enabled) return;
    if (!await ref.read(deviceUnlockerProvider).unlock()) return;
    await ref.read(appLockStoreProvider).save(enabled);
    state = AsyncData((method: setting.method, enabled: enabled));
  }
}

final appLockSettingProvider =
    AsyncNotifierProvider<AppLockSettingController, AppLockSetting?>(
      AppLockSettingController.new,
    );

/// Whether the credentials of "Resta connesso" are on the device.
final rememberedProvider = FutureProvider<bool>((ref) async {
  ref.watch(authControllerProvider.select((auth) => auth.value));
  return await ref.read(credentialStoreProvider).read() != null;
});

/// Whether the app is locked now: at every start, and when it comes back
/// after more than [grace].
class AppLockController extends Notifier<bool> {
  /// Not at once: opening the mail or a map is not leaving.
  static const grace = Duration(minutes: 5);

  DateTime? _leftAt;

  /// Decided when leaving, to cover the pages at once when coming back.
  bool _needed = false;

  @override
  bool build() {
    // With the login on screen there is nothing to protect.
    ref.listen(authControllerProvider, (_, auth) {
      if (auth.value == AuthStatus.loggedOut) state = false;
    });
    return false;
  }

  Future<bool> _isNeeded() async {
    if (ref.read(authControllerProvider).value == AuthStatus.loggedOut) {
      return false;
    }
    if (await ref.read(credentialStoreProvider).read() == null) return false;
    final setting = await ref.read(appLockSettingProvider.future);
    return setting?.enabled ?? false;
  }

  /// The app has just started.
  Future<void> enter() async => state = await _isNeeded();

  Future<void> leave(DateTime now) async {
    _leftAt = now;
    _needed = await _isNeeded();
  }

  void comeBack(DateTime now) {
    final leftAt = _leftAt;
    _leftAt = null;
    if (leftAt == null || !_needed) return;
    if (now.difference(leftAt).abs() >= grace) state = true;
  }

  Future<void> unlock() async {
    if (await ref.read(deviceUnlockerProvider).unlock()) state = false;
  }

  /// For who can't unlock: back to the login, which asks for the password.
  /// It stays locked until the session is gone.
  Future<void> usePassword() =>
      ref.read(authControllerProvider.notifier).logout();
}

final appLockProvider = NotifierProvider<AppLockController, bool>(
  AppLockController.new,
);
