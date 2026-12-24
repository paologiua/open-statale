import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';
import 'package:open_statale/models/student_email.dart';
import 'package:open_statale/services/credential_store.dart';
import 'package:open_statale/services/timetable_store.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

part 'auth_controller.g.dart';

enum AuthStatus { loggedIn, loggedOut }

/// Session state. While a login runs the state is loading but keeps its
/// previous value; a failed login becomes an error that still carries
/// [AuthStatus.loggedOut], so views can tell "show the form" from "show
/// what went wrong". An error without a value means that the saved session
/// couldn't be checked.
///
/// With "Resta connesso" the credentials are kept in the [CredentialStore],
/// and an expired session is renewed with them ([renewSession]) instead of
/// sending the student back to the login.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  /// The renewal under way: requests that find the session expired at the
  /// same time wait for the same one.
  Future<bool>? _renewal;

  /// Whether the last login asked for "Resta connesso" but the device
  /// refused to keep the credentials.
  bool get credentialsNotSaved => _credentialsNotSaved;
  bool _credentialsNotSaved = false;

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
    _credentialsNotSaved = false;
    try {
      // Before the password goes anywhere.
      if (!isStudentEmail(username)) throw const NotAStudentException();
      await ref.read(unimiDataSourceProvider).login(username, password);
      await _forgetStudent();
      final store = ref.read(credentialStoreProvider);
      if (remember) {
        try {
          await store.save((username: username, password: password));
        } catch (_) {
          // Logged in all the same. Nothing half saved.
          _credentialsNotSaved = true;
          await store.clear();
        }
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
    await _forgetStudent();
    await ref.read(unimiDataSourceProvider).logout();
    await ref.read(unimiWebOpenerProvider).clearSession();
    state = const AsyncData(AuthStatus.loggedOut);
  }

  /// Whose timetable it is, and the lessons kept for when they can't be
  /// downloaded: the next student on this device must not see them.
  Future<void> _forgetStudent() async {
    try {
      await ref.read(timetableStoreProvider).forgetStudent();
    } catch (_) {
      // Not a reason to keep the student in, or out.
    }
  }

  /// Logs in again with the saved credentials, if the student chose "Resta
  /// connesso". Returns whether the session is valid again; throws if the
  /// university can't be reached.
  Future<bool> renewSession() =>
      _renewal ??= _renew().whenComplete(() => _renewal = null);

  /// One attempt only: CAS may lock an account after several failed ones.
  /// Once CAS has refused them, for whatever reason, the credentials are
  /// forgotten; if it couldn't be reached, they are kept for the next time.
  Future<bool> _renew() async {
    final store = ref.read(credentialStoreProvider);
    final credentials = await store.read();
    if (credentials == null) return false;
    if (!isStudentEmail(credentials.username)) {
      await store.clear();
      return false;
    }
    try {
      await ref
          .read(unimiDataSourceProvider)
          .login(credentials.username, credentials.password, renewing: true);
      return true;
    } on InvalidCredentialsException {
      await store.clear();
      return false;
    } on UnexpectedLoginException {
      await store.clear();
      return false;
    }
  }

  /// Called when the server no longer accepts the saved session, or when the
  /// student would rather log in than wait for it to be checked.
  void sessionExpired() => state = const AsyncData(AuthStatus.loggedOut);
}
