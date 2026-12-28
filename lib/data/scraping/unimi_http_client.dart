import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:open_statale/diagnostics/diagnostics_interceptor.dart';

/// HTTP client for the unimia portal and the CAS login.
///
/// Redirects are followed by hand: dart:io only auto-follows GET redirects,
/// and when it does, the cookie manager never sees the intermediate
/// Set-Cookie headers (where the CAS ticket turns into a unimia session).
class UnimiHttpClient {
  UnimiHttpClient({required this._cookieJar, Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options
      ..followRedirects = false
      ..validateStatus = ((status) => status != null && status < 500)
      ..responseType = ResponseType.plain
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 30)
      ..headers.addAll(const {
        'User-Agent': userAgent,
        'Accept':
            'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        'Accept-Language': 'it-IT,it;q=0.9',
      });
    _dio.interceptors
      ..add(CookieManager(_cookieJar))
      ..add(DiagnosticsInterceptor());
  }

  /// The browser the requests claim to come from. The app's web view uses
  /// it too.
  static const userAgent =
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) '
      'AppleWebKit/605.1.15 (KHTML, like Gecko) '
      'Version/18.0 Safari/605.1.15';

  static const _maxRedirects = 15;

  final CookieJar _cookieJar;
  final Dio _dio;

  Future<Response<String>> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) => _follow(
    _dio.get<String>(
      url,
      queryParameters: queryParameters,
      options: headers == null ? null : Options(headers: headers),
    ),
  );

  /// Where [url] redirects to, without going there. Null if it doesn't
  /// redirect.
  Future<Uri?> getRedirect(
    String url, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _dio.get<String>(
      url,
      queryParameters: queryParameters,
    );
    final status = response.statusCode ?? 0;
    final location = response.headers.value('location');
    if (status < 300 || status >= 400 || location == null) return null;
    return response.realUri.resolve(location);
  }

  Future<Response<String>> postForm(
    String url,
    Map<String, String> fields, {
    Map<String, String>? headers,
  }) => _follow(
    _dio.post<String>(
      url,
      data: fields,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: headers,
      ),
    ),
  );

  /// A JSON request body, for the APIs of the booking portals. Redirects
  /// aren't followed: these APIs answer directly.
  Future<Response<String>> postJson(
    String url,
    Object? body, {
    Map<String, String>? headers,
  }) => _dio.post<String>(
    url,
    data: body == null ? null : jsonEncode(body),
    options: Options(contentType: Headers.jsonContentType, headers: headers),
  );

  /// A file, such as a PDF, following redirects like [get].
  Future<Response<List<int>>> getBytes(String url) async {
    var response = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    for (var hops = 0; hops < _maxRedirects; hops++) {
      final status = response.statusCode ?? 0;
      final location = response.headers.value('location');
      if (status < 300 || status >= 400 || location == null) return response;
      response = await _dio.get<List<int>>(
        response.realUri.resolve(location).toString(),
        options: Options(responseType: ResponseType.bytes),
      );
    }
    throw StateError('Too many redirects');
  }

  Future<void> clearCookies() => _cookieJar.deleteAll();

  /// The cookies sent with a request to [uri].
  Future<List<Cookie>> cookiesFor(Uri uri) => _cookieJar.loadForRequest(uri);

  /// Follows 30x responses as GET requests, like a browser does.
  Future<Response<String>> _follow(Future<Response<String>> first) async {
    var response = await first;
    for (var hops = 0; hops < _maxRedirects; hops++) {
      final status = response.statusCode ?? 0;
      final location = response.headers.value('location');
      if (status < 300 || status >= 400 || location == null) return response;
      response = await _dio.get<String>(
        response.realUri.resolve(location).toString(),
      );
    }
    throw StateError('Too many redirects');
  }
}
