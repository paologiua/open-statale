import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:open_statale/data/unimi_data_source.dart';

import 'diagnostics_log.dart';

/// Notes in [DiagnosticsLog] the providers that fail, which is when the
/// user sees an error. Not the failures that aren't bugs: an expired
/// session, credentials refused, a booking the library portal refuses with
/// its own message, or the network (the request is already in the log).
final class DiagnosticsObserver extends ProviderObserver {
  DiagnosticsObserver([DiagnosticsLog? log])
    : _log = log ?? DiagnosticsLog.shared;

  final DiagnosticsLog _log;

  static bool isExpected(Object error) =>
      error is SessionExpiredException ||
      error is InvalidCredentialsException ||
      error is UnexpectedLoginException ||
      error is LibraryBookingException ||
      error is DioException;

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    // The error itself, not Riverpod's wrapper around a dependency's one:
    // recorded once, where it first failed.
    final cause = rootCause(error);
    if (isExpected(cause)) return;
    // The name, never the provider itself: a family's argument can be a
    // URL or a name.
    final provider = context.provider;
    _log.record(
      DiagnosticKind.provider,
      where: provider.name ?? provider.runtimeType.toString(),
      error: cause,
      stack: error is ProviderException ? _stackOf(error) : stackTrace,
    );
  }

  static StackTrace _stackOf(ProviderException error) {
    Object e = error;
    var stack = error.stackTrace;
    while (e is ProviderException) {
      stack = e.stackTrace;
      e = e.exception;
    }
    return stack;
  }
}
