// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Session state. While a login runs the state is loading but keeps its
/// previous value; a failed login becomes an error that still carries
/// [AuthStatus.loggedOut], so views can tell "show the form" from "show
/// what went wrong". An error without a value means that the saved session
/// couldn't be checked.
///
/// With "Resta connesso" the credentials are kept in the [CredentialStore],
/// and an expired session is renewed with them ([renewSession]) instead of
/// sending the student back to the login.

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Session state. While a login runs the state is loading but keeps its
/// previous value; a failed login becomes an error that still carries
/// [AuthStatus.loggedOut], so views can tell "show the form" from "show
/// what went wrong". An error without a value means that the saved session
/// couldn't be checked.
///
/// With "Resta connesso" the credentials are kept in the [CredentialStore],
/// and an expired session is renewed with them ([renewSession]) instead of
/// sending the student back to the login.
final class AuthControllerProvider
    extends $AsyncNotifierProvider<AuthController, AuthStatus> {
  /// Session state. While a login runs the state is loading but keeps its
  /// previous value; a failed login becomes an error that still carries
  /// [AuthStatus.loggedOut], so views can tell "show the form" from "show
  /// what went wrong". An error without a value means that the saved session
  /// couldn't be checked.
  ///
  /// With "Resta connesso" the credentials are kept in the [CredentialStore],
  /// and an expired session is renewed with them ([renewSession]) instead of
  /// sending the student back to the login.
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();
}

String _$authControllerHash() => r'd6d092b4289468822dc68f2689d73b1be35da897';

/// Session state. While a login runs the state is loading but keeps its
/// previous value; a failed login becomes an error that still carries
/// [AuthStatus.loggedOut], so views can tell "show the form" from "show
/// what went wrong". An error without a value means that the saved session
/// couldn't be checked.
///
/// With "Resta connesso" the credentials are kept in the [CredentialStore],
/// and an expired session is renewed with them ([renewSession]) instead of
/// sending the student back to the login.

abstract class _$AuthController extends $AsyncNotifier<AuthStatus> {
  FutureOr<AuthStatus> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AuthStatus>, AuthStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AuthStatus>, AuthStatus>,
              AsyncValue<AuthStatus>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
