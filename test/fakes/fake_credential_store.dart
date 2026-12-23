import 'package:open_statale/services/credential_store.dart';

/// Keeps "Resta connesso" credentials in memory, for tests.
class FakeCredentialStore implements CredentialStore {
  FakeCredentialStore([this.saved]);

  Credentials? saved;

  /// Whether [save] fails, like a broken keychain.
  bool broken = false;

  @override
  Future<Credentials?> read() async => saved;

  @override
  Future<void> save(Credentials credentials) async {
    if (broken) throw StateError('No keychain');
    saved = credentials;
  }

  @override
  Future<void> clear() async => saved = null;
}
