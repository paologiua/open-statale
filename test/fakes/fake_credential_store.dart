import 'package:open_statale/services/credential_store.dart';

/// Keeps "Resta connesso" credentials in memory, for tests.
class FakeCredentialStore implements CredentialStore {
  FakeCredentialStore([this.saved]);

  Credentials? saved;

  @override
  Future<Credentials?> read() async => saved;

  @override
  Future<void> save(Credentials credentials) async => saved = credentials;

  @override
  Future<void> clear() async => saved = null;
}
