import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:open_statale/diagnostics/issue_report.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'issue_reporter.g.dart';

/// The issue a report became.
class SentReport {
  const SentReport({
    required this.url,
    required this.number,
    required this.duplicate,
  });

  final String url;
  final int number;

  /// The problem had been reported already: the report went to that issue.
  final bool duplicate;
}

/// The report couldn't be sent, with a message for the user.
class ReportFailedException implements Exception {
  const ReportFailedException(this.message);

  final String message;

  @override
  String toString() => 'ReportFailedException: $message';
}

/// Sends reports to the issues of the repository on GitHub. Replaceable in
/// tests.
abstract interface class IssueReporter {
  /// Throws [ReportFailedException] if it can't be sent.
  Future<SentReport> send(IssueReport report);
}

/// Sends reports through the Worker of `tool/report-worker`, which keeps
/// the GitHub token: the app has none.
class WorkerIssueReporter implements IssueReporter {
  WorkerIssueReporter({this.endpoint = defaultEndpoint, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              responseType: ResponseType.plain,
              validateStatus: (_) => true,
            ),
          );

  /// The Worker's address. Not a secret: it only accepts reports. Another
  /// one, such as a test Worker, can be given when building:
  /// `--dart-define=REPORT_URL=https://….workers.dev/report`.
  static const defaultEndpoint = String.fromEnvironment(
    'REPORT_URL',
    defaultValue: 'https://open-statale-report.paologiua.workers.dev/report',
  );

  final String endpoint;
  final Dio _dio;

  @override
  Future<SentReport> send(IssueReport report) async {
    if (endpoint.isEmpty) {
      throw const ReportFailedException(
        'Le segnalazioni non sono attive in questa versione dell\'app.',
      );
    }
    final Response<String> response;
    try {
      final app = await appInfo();
      response = await _dio.post<String>(
        endpoint,
        data: jsonEncode({
          'kind': report.automatic ? 'auto' : 'manual',
          'title': report.title,
          'body': report.body,
          'fingerprint': ?report.fingerprint,
        }),
        options: Options(
          contentType: Headers.jsonContentType,
          headers: {'X-App': 'open-statale/${app.version}'},
        ),
      );
    } catch (_) {
      throw const ReportFailedException(
        'Non riesco a inviare la segnalazione. Controlla la connessione e '
        'riprova.',
      );
    }
    final status = response.statusCode ?? 0;
    final answer = _json(response.data);
    if (status == 429) {
      throw ReportFailedException(
        answer?['error'] == 'too many reports today'
            ? 'Oggi sono arrivate molte segnalazioni. Riprova domani.'
            : 'Hai inviato molte segnalazioni di seguito. Riprova tra un '
                  'minuto.',
      );
    }
    if (status >= 300 || answer == null) {
      throw const ReportFailedException(
        'Il servizio delle segnalazioni non risponde. Riprova più tardi.',
      );
    }
    final url = answer['url'];
    final number = answer['number'];
    return SentReport(
      url: url is String ? url : '',
      number: number is int ? number : 0,
      duplicate: answer['duplicate'] == true,
    );
  }

  static Map<String, Object?>? _json(String? text) {
    try {
      final value = jsonDecode(text ?? '');
      return value is Map<String, Object?> ? value : null;
    } on FormatException {
      return null;
    }
  }
}

/// The version of the app and of the system, read once: again next time
/// if it failed.
Future<AppInfo> appInfo() => _appInfo ??= () async {
  try {
    final package = await PackageInfo.fromPlatform();
    return AppInfo(
      version: '${package.version} (${package.buildNumber})',
      system: '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    );
  } catch (_) {
    _appInfo = null;
    rethrow;
  }
}();

Future<AppInfo>? _appInfo;

@Riverpod(keepAlive: true)
IssueReporter issueReporter(Ref ref) => WorkerIssueReporter();

@Riverpod(keepAlive: true)
Future<AppInfo> currentAppInfo(Ref ref) => appInfo();
