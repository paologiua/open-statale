import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The username and password of "Resta connesso".
typedef Credentials = ({String username, String password});

/// Keeps the credentials of a student who chose "Resta connesso", so the
/// app can log in again by itself when a session expires. Replaceable in
/// tests.
abstract interface class CredentialStore {
  Future<Credentials?> read();
  Future<void> save(Credentials credentials);
  Future<void> clear();
}

/// The iOS keychain (this device only, never in iCloud) and the Android
/// keystore.
class SecureCredentialStore implements CredentialStore {
  const SecureCredentialStore();

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  static const _usernameKey = 'unimi_username';
  static const _passwordKey = 'unimi_password';

  @override
  Future<Credentials?> read() async {
    try {
      final username = await _storage.read(key: _usernameKey);
      final password = await _storage.read(key: _passwordKey);
      if (username == null || password == null) return null;
      return (username: username, password: password);
    } catch (_) {
      // An unreadable keychain is like an empty one: log in by hand.
      return null;
    }
  }

  @override
  Future<void> save(Credentials credentials) async {
    await _storage.write(key: _usernameKey, value: credentials.username);
    await _storage.write(key: _passwordKey, value: credentials.password);
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: _usernameKey);
      await _storage.delete(key: _passwordKey);
    } catch (_) {
      // Nothing to forget.
    }
  }
}

/// Declared by hand, like the other services replaced in tests.
final credentialStoreProvider = Provider<CredentialStore>(
  (ref) => const SecureCredentialStore(),
);
