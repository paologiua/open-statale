import 'dart:collection';

/// What went wrong.
enum DiagnosticKind {
  /// A request failed or was answered with an error status.
  http,

  /// A controller failed to load: the user saw an error.
  provider,

  /// An error nobody caught.
  crash,

  /// A page didn't look like the app expects.
  parse,
}

/// Something that went wrong, kept on the device until the user reports it.
/// Never holds a page, a query string, a cookie or a header: only what is
/// needed to find the code that failed.
class DiagnosticEvent {
  DiagnosticEvent({
    required this.time,
    required this.kind,
    required this.where,
    required this.type,
    required this.message,
    this.stack = const [],
    this.skeleton,
  });

  final DateTime time;
  final DiagnosticKind kind;

  /// The provider, the request ("GET unimia.unimi.it/portal/…") or the
  /// method where it happened.
  final String where;

  /// The class of the error, or the HTTP status.
  final String type;

  /// The message of the error, with personal data removed.
  final String message;

  /// The first frames of the app's own code.
  final List<String> stack;

  /// For [DiagnosticKind.parse], the tags of the page without its text: see
  /// `htmlSkeleton`.
  final String? skeleton;

  /// The same for the same bug, whoever meets it: groups the reports into
  /// one issue.
  String get fingerprint => diagnosticFingerprint(
    [kind.name, type, _digits(where), ...stack.take(1).map(_digits)].join('|'),
  );

  static String _digits(String s) => s.replaceAll(RegExp(r'\d+'), '#');
}

/// The last [capacity] problems met since the app started. In memory only:
/// nothing is written to disk and nothing leaves the device until the user
/// sends a report.
class DiagnosticsLog {
  DiagnosticsLog({this.capacity = 30, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// The log of the app, for the data layer and the error handlers, which
  /// live outside Riverpod.
  static final shared = DiagnosticsLog();

  final int capacity;
  final DateTime Function() _now;
  final _events = ListQueue<DiagnosticEvent>();

  /// The errors already recorded, with their event: one that reaches a
  /// provider after the data layer noted it isn't recorded twice.
  final _recorded = Expando<DiagnosticEvent>();

  List<DiagnosticEvent> get events => List.unmodifiable(_events);

  /// What must never be in an event or a report, such as the name of the
  /// student logged in: set when their data is loaded.
  List<String> personal = const [];

  DiagnosticEvent? get last => _events.lastOrNull;

  bool wasRecorded(Object error) => eventFor(error) != null;

  /// The event recorded for [error], if it was.
  DiagnosticEvent? eventFor(Object? error) =>
      error == null || !_canMark(error) ? null : _recorded[error];

  /// Records [error], once. [type] and [message] replace those of the
  /// error, when it tells too much or too little.
  DiagnosticEvent? record(
    DiagnosticKind kind, {
    required String where,
    required Object error,
    StackTrace? stack,
    String? skeleton,
    String? type,
    String? message,
  }) {
    if (wasRecorded(error)) return null;
    final event = add(
      DiagnosticEvent(
        time: _now(),
        kind: kind,
        where: sanitize(where),
        type: type ?? error.runtimeType.toString(),
        message: sanitize(message ?? appMessage(error, stack), also: personal),
        stack: appFrames(stack),
        skeleton: skeleton,
      ),
    );
    if (_canMark(error)) _recorded[error] = event;
    return event;
  }

  DiagnosticEvent add(DiagnosticEvent event) {
    _events.addLast(event);
    while (_events.length > capacity) {
      _events.removeFirst();
    }
    return event;
  }

  void clear() => _events.clear();

  /// Expando refuses strings, numbers, booleans and null.
  static bool _canMark(Object error) =>
      error is! String && error is! num && error is! bool;
}

/// The message of [error] only if the app's own code threw it, with
/// [stack] starting there: those are written in the app, and a test
/// checks the values they put in. The messages of libraries and of Flutter
/// can quote what they read or show (an answer, the text of a widget), so
/// they are left out: their type is enough to start from.
String appMessage(Object error, StackTrace? stack) {
  final top = stack?.toString().trimLeft().split('\n').first ?? '';
  if (!top.contains('package:open_statale/')) return '';
  final text = switch (error) {
    // The value is an address, which can carry a ticket.
    ArgumentError(:final name, :final message) => [
      ?name,
      if (message != null) '$message',
    ].join(': '),
    FormatException(:final message) => message,
    StateError(:final message) => message,
    _ => '',
  };
  return text.length > 300 ? '${text.substring(0, 300)}…' : text;
}

/// The frames of [stack] in the app's own code, at most [max], without the
/// columns: those of packages and of Flutter say little and change often.
List<String> appFrames(StackTrace? stack, {int max = 8}) {
  if (stack == null) return const [];
  final frame = RegExp(r'package:open_statale/([^\s)]+?)(?::\d+)?\)?$');
  return [
    for (final line in stack.toString().split('\n'))
      if (frame.firstMatch(line.trim()) case final match?) match.group(1)!,
  ].take(max).toList();
}

/// [text] without what could identify the student: e-mail addresses, tax
/// codes, the query strings of URLs (tickets, tokens) and long numbers
/// (student numbers, codes), and without any of the [also] strings, such as
/// the name of who is logged in.
String sanitize(String text, {Iterable<String> also = const []}) {
  var out = text
      .replaceAll(RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+'), '<email>')
      .replaceAll(
        RegExp(
          r'\b[A-Z]{6}\d{2}[A-Z]\d{2}[A-Z]\d{3}[A-Z]\b',
          caseSensitive: false,
        ),
        '<codice fiscale>',
      )
      .replaceAll(RegExp(r'\?[^\s#)"]*'), '?…')
      .replaceAll(RegExp(r'\d{5,}'), '<numero>')
      // Phone numbers written in groups: "333 123 4567", "+39 02 1234 567".
      .replaceAll(
        RegExp(r'(\+\d{1,3}[\s.-]?)?\d{2,4}([\s.-]\d{2,4}){2,3}\b'),
        '<numero>',
      );
  for (final word in also) {
    final trimmed = word.trim();
    if (trimmed.length < 3) continue;
    out = out.replaceAll(
      RegExp(RegExp.escape(trimmed), caseSensitive: false),
      '<nome>',
    );
  }
  return out;
}

/// A short, stable hash of [text] (FNV-1a, 32 bits) in hex.
String diagnosticFingerprint(String text) {
  var hash = 0x811c9dc5;
  for (final unit in text.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
