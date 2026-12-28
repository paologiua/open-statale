import 'dart:collection';

import 'package:flutter_riverpod/misc.dart' show ProviderException;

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
  var _recorded = Expando<DiagnosticEvent>();

  List<DiagnosticEvent> get events => List.unmodifiable(_events);

  /// What must never be in an event or a report, such as the name of the
  /// student logged in: set when their data is loaded.
  List<String> personal = const [];

  /// Adds [strings] to [personal], such as what another service knows of
  /// the student.
  void remember(Iterable<String> strings) => personal = {
    ...personal,
    ...strings.where((s) => s.trim().isNotEmpty),
  }.toList();

  /// Forgets everything of the session that ended: the events, which can
  /// be about that student, and what was known of them.
  void forget() {
    _events.clear();
    // An error still on screen must not bring back its event.
    _recorded = Expando<DiagnosticEvent>();
    personal = const [];
  }

  DiagnosticEvent? get last => _events.lastOrNull;

  bool wasRecorded(Object error) => eventFor(error) != null;

  /// The event recorded for [error], if it was.
  DiagnosticEvent? eventFor(Object? error) {
    if (error == null) return null;
    final cause = rootCause(error);
    return _canMark(cause) ? _recorded[cause] : null;
  }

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

/// [text] without what could identify the student or their session:
/// tokens and session ids, path parameters, e-mail addresses, tax codes,
/// the query strings of URLs (tickets), long numbers (student numbers,
/// codes) and phone numbers, and without any of the [also] strings, such
/// as the name of who is logged in.
String sanitize(String text, {Iterable<String> also = const []}) {
  var out = text;
  // The markers are in square brackets: GitHub would take "<nome>" for a
  // tag and hide it.
  // First what is known of the student, longest first: once a number in it
  // has become "[numero]", an address or a phone number would no longer
  // match whole.
  final known = [
    for (final word in also)
      if (word.trim().length >= 3) word.trim(),
  ]..sort((a, b) => b.length.compareTo(a.length));
  for (final word in known) {
    // Whole words: "-" and "_" separate them, as in "mario-rossi".
    out = out.replaceAll(
      RegExp(
        '(?<![\\p{L}\\p{N}])${RegExp.escape(word)}(?![\\p{L}\\p{N}])',
        caseSensitive: false,
        unicode: true,
      ),
      '[nome]',
    );
  }
  return out
      // Tokens: a JWT ("eyJ…"), then any long run of letters and digits
      // (session ids, keys), which no word of a message is.
      .replaceAll(RegExp(r'eyJ[\w-]*(\.[\w-]*){0,2}'), '[token]')
      .replaceAll(
        RegExp(r'(?=[\w-]*\d)(?=[\w-]*[A-Za-z])[\w-]{20,}'),
        '[token]',
      )
      // Path parameters, such as ";jsessionid=…".
      .replaceAll(RegExp(r';[\w-]+=[^/?#\s]*'), ';…')
      .replaceAll(RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+'), '[email]')
      .replaceAll(_fiscalCode, '[codice fiscale]')
      .replaceAll(RegExp(r'\?[^\s#)"]*'), '?…')
      .replaceAll(RegExp(r'\d{5,}'), '[numero]')
      // Phone numbers written in groups: "333 123 4567", "+39 02 1234 567".
      .replaceAll(
        RegExp(r'(\+\d{1,3}[\s.-]?)?\d{2,4}([\s.-]\d{2,4}){2,3}\b'),
        '[numero]',
      );
}

/// An Italian tax code, also "omocodico" and stuck to other text, as in
/// "cfRSSMRA85T10A562S". Letters replace the digits from the last one
/// back, so the first digit of the year is a digit in all but the rarest
/// codes: it keeps a run of plain letters, such as the name of a class,
/// from looking like one.
final _fiscalCode = RegExp(
  r'[A-Z]{6}\d[0-9LMNPQRSTUV][A-Z][0-9LMNPQRSTUV]{2}[A-Z]'
  r'[0-9LMNPQRSTUV]{3}[A-Z]',
  caseSensitive: false,
);

/// The user of an e-mail [address] and its parts, split at ".", "_" and
/// "-": "mario.rossi" and "mario", "rossi". Never the domain, which is in
/// every address of the university.
List<String> userOf(String address) {
  final user = address.trim().split('@').first;
  return [user, ...user.split(RegExp(r'[._-]'))];
}

/// The error behind [error]: Riverpod wraps the error of a provider in a
/// [ProviderException] for the providers that depend on it.
Object rootCause(Object error) {
  var cause = error;
  while (cause is ProviderException) {
    cause = cause.exception;
  }
  return cause;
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
