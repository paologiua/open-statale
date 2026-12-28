import 'package:dio/dio.dart';

import 'diagnostics_log.dart';

/// Notes in [DiagnosticsLog] the requests that fail or are answered with an
/// error status. Only the method, host and path are kept: never the query,
/// the headers, the cookies or the body.
class DiagnosticsInterceptor extends Interceptor {
  DiagnosticsInterceptor([DiagnosticsLog? log])
    : _log = log ?? DiagnosticsLog.shared;

  final DiagnosticsLog _log;

  static String describe(RequestOptions options) {
    final uri = options.uri;
    return sanitize('${options.method} ${uri.host}${uri.path}');
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final status = response.statusCode ?? 0;
    if (status >= 400) {
      _log.add(
        DiagnosticEvent(
          time: DateTime.now(),
          kind: DiagnosticKind.http,
          where: describe(response.requestOptions),
          type: 'HTTP $status',
          message: '',
        ),
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode;
    _log.record(
      DiagnosticKind.http,
      where: describe(err.requestOptions),
      error: err,
      type: status == null ? 'DioException.${err.type.name}' : 'HTTP $status',
      // The message of a DioException repeats the URL with its query.
      message: '',
    );
    handler.next(err);
  }
}
