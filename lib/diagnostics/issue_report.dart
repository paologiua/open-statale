import 'package:dio/dio.dart';
import 'package:open_statale/data/unimi_data_source.dart';

import 'diagnostics_log.dart';

/// The app and the system it runs on, for the report.
class AppInfo {
  const AppInfo({required this.version, required this.system});

  /// "1.0.0 (1)".
  final String version;

  /// "ios 18.2".
  final String system;
}

/// A report ready to send: what the issue on GitHub will say, exactly as
/// the user saw it before sending.
class IssueReport {
  const IssueReport({
    required this.automatic,
    required this.title,
    required this.body,
    this.fingerprint,
  });

  /// Started from an error the app met, not from the profile.
  final bool automatic;
  final String title;
  final String body;

  /// The same for the same bug: reports with one go to the same issue.
  final String? fingerprint;
}

/// Whether [error] is worth a report: not when the network is missing or
/// the session has expired. Null is: the user reports what they saw.
bool isReportable(Object? error) =>
    switch (error == null ? null : rootCause(error)) {
      SessionExpiredException() || InvalidCredentialsException() => false,
      DioException(:final type) => const {
        DioExceptionType.badResponse,
        DioExceptionType.badCertificate,
        DioExceptionType.unknown,
      }.contains(type),
      _ => true,
    };

/// What the Worker puts before the title of every issue it opens.
const issueTitlePrefix = '[Report] ';

/// The longest a title can be on GitHub, for the Worker.
const maxTitleLength = 120;

/// The longest body the Worker accepts.
const maxBodyLength = 20000;

/// The longest description: with the technical details (a skeleton of at
/// most 4000 characters, 10 events, a few frames) the body stays within
/// [maxBodyLength], so its sections and fingerprint are never cut away.
const maxDescriptionLength = 8000;

/// The report of [description] and, with [technical], of [event] (the
/// error the report starts from) and the [recent] ones, in English like
/// the other issues: only the description is in the user's words.
/// [personal] are strings never to send, such as the student's name;
/// e-mails, tax codes, long numbers and query strings never go either.
IssueReport composeReport({
  required String description,
  required AppInfo app,
  DiagnosticEvent? event,
  List<DiagnosticEvent> recent = const [],
  bool technical = true,
  Iterable<String> personal = const [],
}) {
  String clean(String text) => sanitize(text, also: personal);
  // Cleaned whole, then cut: a cut tax code or address is no longer
  // recognised.
  final described = _cut(clean(description.trim()), maxDescriptionLength);
  final events = technical
      ? [
          for (final e in recent.reversed.take(10))
            if (!identical(e, event)) e,
        ]
      : const <DiagnosticEvent>[];
  final error = technical ? event : null;

  final title = switch (error) {
    final e? => '${e.type} in ${e.where}',
    null when described.isNotEmpty => described.split('\n').first,
    null => 'Report',
  };

  final body = StringBuffer()
    ..writeln('### Description')
    ..writeln()
    ..writeln(described.isEmpty ? '_No description._' : described)
    ..writeln()
    ..writeln('### Environment')
    ..writeln()
    ..writeln('- App: ${app.version}')
    ..writeln('- System: ${app.system}');
  if (error != null) {
    body
      ..writeln()
      ..writeln('### Error')
      ..writeln()
      ..writeln('- Type: `${error.type}` (${error.kind.name})')
      ..writeln('- Where: `${clean(error.where)}`');
    if (error.message.isNotEmpty) {
      body.writeln('- Message: ${_inline(clean(error.message))}');
    }
    if (error.stack.isNotEmpty) {
      body
        ..writeln()
        ..writeln('```')
        ..writeln(error.stack.join('\n'))
        ..writeln('```');
    }
    if (error.skeleton case final skeleton? when skeleton.isNotEmpty) {
      body
        ..writeln()
        ..writeln('<details><summary>Page structure</summary>')
        ..writeln()
        ..writeln('```')
        ..writeln(clean(skeleton).trimRight())
        ..writeln('```')
        ..writeln()
        ..writeln('</details>');
    }
  }
  if (events.isNotEmpty) {
    body
      ..writeln()
      ..writeln('### Recent events')
      ..writeln()
      ..writeln('| Time | Kind | Where | Error |')
      ..writeln('| --- | --- | --- | --- |');
    for (final e in events) {
      final time = e.time.toIso8601String().substring(11, 19);
      final what = [
        e.type,
        if (e.message.isNotEmpty) clean(e.message),
      ].join(': ').replaceAll('|', '/').replaceAll('\n', ' ');
      body.writeln(
        '| $time | ${e.kind.name} | `${clean(e.where)}` | ${_cut(what, 160)} |',
      );
    }
  }
  final fingerprint = error?.fingerprint;
  // After the cleaning, which would take its digits for a number.
  if (fingerprint != null) {
    body
      ..writeln()
      ..writeln('<sub>Fingerprint: `fp-$fingerprint`</sub>');
  }

  return IssueReport(
    automatic: event != null,
    title: _cut(clean(title), maxTitleLength),
    body: _cut(body.toString(), maxBodyLength),
    fingerprint: fingerprint,
  );
}

String _inline(String text) =>
    '`${_cut(text.replaceAll('`', "'"), 300)}`'.replaceAll('\n', ' ');

String _cut(String text, int max) =>
    text.length <= max ? text : '${text.substring(0, max - 1)}…';
