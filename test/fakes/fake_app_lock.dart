import 'package:open_statale/services/app_lock_store.dart';
import 'package:open_statale/services/device_unlocker.dart';

/// A device that recognises its owner when [recognises].
class FakeDeviceUnlocker implements DeviceUnlocker {
  FakeDeviceUnlocker([this.available]);

  UnlockMethod? available;
  bool recognises = true;
  int asked = 0;

  @override
  Future<UnlockMethod?> method() async => available;

  @override
  Future<bool> unlock() async {
    asked++;
    return recognises;
  }
}

class FakeAppLockStore implements AppLockStore {
  FakeAppLockStore([this.saved]);

  bool? saved;

  @override
  Future<bool?> load() async => saved;

  @override
  Future<void> save(bool enabled) async => saved = enabled;
}
