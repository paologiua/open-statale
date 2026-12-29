import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';
import 'package:open_statale/models/student_email.dart';
import 'package:open_statale/services/credential_store.dart';
import 'package:open_statale/services/exam_alerts_store.dart';
import 'package:open_statale/services/exam_notifier.dart';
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
    if (restored) {
      // The address of "Resta connesso", if saved: else the name is known
      // once the home page is read.
      final saved = await _savedCredentials();
      if (saved != null) _rememberUser(saved.username);
      return AuthStatus.loggedIn;
    }
    if (await _renew()) return AuthStatus.loggedIn;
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
      await _quietly(_keepAlertsFor(username));
      _rememberUser(username);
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
    await _quietly(ref.read(examAlertsStoreProvider).clear());
    await _quietly(ref.read(examNotifierProvider).clear());
    await ref.read(unimiDataSourceProvider).logout();
    await ref.read(unimiWebOpenerProvider).clearSession();
    // Again: what failed while logging out was still about this student.
    DiagnosticsLog.shared.forget();
    state = const AsyncData(AuthStatus.loggedOut);
  }

  /// The notifications of who was here before must not reach another student.
  Future<void> _keepAlertsFor(String username) async {
    final store = ref.read(examAlertsStoreProvider);
    await store.keepFor(username);
    if ((await store.load()).isEmpty) {
      await ref.read(examNotifierProvider).clear();
    }
  }

  /// Whose timetable it is, and the lessons kept for when they can't be
  /// downloaded: the next student on this device must not see them.
  /// The problems noted for problem reports too, which can be about them.
  Future<void> _forgetStudent() async {
    DiagnosticsLog.shared.forget();
    await _quietly(ref.read(timetableStoreProvider).forgetStudent());
  }

  /// What fails on the device is not a reason to keep the student in, or out.
  Future<void> _quietly(Future<void> change) async {
    try {
      await change;
    } catch (_) {}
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
      _rememberUser(credentials.username);
      return true;
    } on InvalidCredentialsException {
      await store.clear();
      return false;
    } on UnexpectedLoginException {
      await store.clear();
      return false;
    }
  }

  /// Keeps "nome.cognome" out of problem reports from the login on, before
  /// the name is read from the home page: only the part before "@", whose
  /// domain is in every address of the university.
  static void _rememberUser(String email) =>
      DiagnosticsLog.shared.remember(userOf(email));

  /// Called when the server no longer accepts the saved session, or when the
  /// student would rather log in than wait for it to be checked.
  void sessionExpired() {
    // Whoever logs in next may be someone else.
    DiagnosticsLog.shared.forget();
    state = const AsyncData(AuthStatus.loggedOut);
  }

  Future<Credentials?> _savedCredentials() async {
    try {
      return await ref.read(credentialStoreProvider).read();
    } catch (_) {
      return null;
    }
  }
}
