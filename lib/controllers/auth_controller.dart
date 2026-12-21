import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';
import 'package:open_statale/services/credential_store.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

part 'auth_controller.g.dart';

enum AuthStatus { loggedIn, loggedOut }

/// Session state. While a login runs the state is loading but keeps its
/// previous value; a failed login becomes an error that still carries
/// [AuthStatus.loggedOut], so views can tell "show the form" from "show
/// what went wrong".
///
/// With "Resta connesso" the credentials are kept in the [CredentialStore],
/// and an expired session is renewed with them ([renewSession]) instead of
/// sending the student back to the login.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  /// The renewal under way: requests that find the session expired at the
  /// same time wait for the same one.
  Future<bool>? _renewal;

  @override
  Future<AuthStatus> build() async {
    final restored = await ref.read(unimiDataSourceProvider).restoreSession();
    if (restored || await _renew()) return AuthStatus.loggedIn;
    return AuthStatus.loggedOut;
  }

  Future<void> login(
    String username,
    String password, {
    bool remember = false,
  }) async {
    state = const AsyncLoading<AuthStatus>();
    try {
      await ref.read(unimiDataSourceProvider).login(username, password);
      final store = ref.read(credentialStoreProvider);
      if (remember) {
        await store.save((username: username, password: password));
      } else {
        await store.clear();
      }
      state = const AsyncData(AuthStatus.loggedIn);
    } catch (error, stackTrace) {
      // Keeps the previous value, loggedOut: Riverpod carries it over.
      state = AsyncError<AuthStatus>(error, stackTrace);
    }
  }

  Future<void> logout() async {
    state = const AsyncLoading<AuthStatus>();
    await ref.read(credentialStoreProvider).clear();
    await ref.read(unimiDataSourceProvider).logout();
    await ref.read(unimiWebOpenerProvider).clearSession();
    state = const AsyncData(AuthStatus.loggedOut);
  }

  /// Logs in again with the saved credentials, if the student chose "Resta
  /// connesso". Returns whether the session is valid again.
  Future<bool> renewSession() =>
      _renewal ??= _renew().whenComplete(() => _renewal = null);

  /// One attempt only: CAS may lock an account after several failed ones.
  /// Rejected credentials are forgotten; a network error keeps them for
  /// the next time.
  Future<bool> _renew() async {
    final store = ref.read(credentialStoreProvider);
    final credentials = await store.read();
    if (credentials == null) return false;
    try {
      await ref
          .read(unimiDataSourceProvider)
          .login(credentials.username, credentials.password);
      return true;
    } on InvalidCredentialsException {
      await store.clear();
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Called when the server no longer accepts the saved session.
  void sessionExpired() => state = const AsyncData(AuthStatus.loggedOut);
}
