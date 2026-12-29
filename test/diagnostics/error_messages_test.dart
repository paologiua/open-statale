import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The values the app's own error messages put in, which go in problem
/// reports (see `appMessage`). Each was checked to say nothing of the
/// student: a status code, a host, which of a fixed list of column names a
/// table has, which of three parts the home page misses, a public page of
/// www.unimi.it.
const checked = {
  r'${loginPage.realUri.host}',
  r'${response.statusCode}',
  r'${knownColumns(headers, _eventColumns)}',
  r'${knownColumns(headers, _resultColumns)}',
  r"${missing.join(', ')}",
  r'$url',
};

/// The errors whose messages `appMessage` sends, and which of their
/// arguments it sends: of `ArgumentError.value` the name and the message,
/// never the value.
const _sent = {
  'StateError': [0],
  'FormatException': [0],
  'ArgumentError': [0, 1],
  'ArgumentError.value': [1, 2],
  'RangeError': [0, 1],
};

/// Why [source]'s messages could carry something unchecked: one line for
/// each argument that is not plain strings, or puts in an unchecked value.
List<String> problems(String source) {
  final call = RegExp(
    r'\b(StateError|FormatException|ArgumentError\.value|ArgumentError|RangeError)\(',
  );
  final out = <String>[];
  for (final match in call.allMatches(source)) {
    final args = _arguments(source, match.end);
    // A pattern ("StateError(:final message)"), not a call.
    if (args.any((a) => a.trim().startsWith(':'))) continue;
    for (final i in _sent[match.group(1)]!) {
      if (i >= args.length) continue;
      final arg = args[i].trim();
      final strings = _strings(arg);
      if (strings == null) {
        out.add('${match.group(1)}: not plain strings: $arg');
        continue;
      }
      for (final value in strings) {
        if (!checked.contains(value)) {
          out.add('${match.group(1)}: unchecked $value in $arg');
        }
      }
    }
  }
  return out;
}

/// The arguments of the call whose "(" ends at [start], split at the top
/// level commas: commas and brackets in strings and in their `${}` don't
/// count.
List<String> _arguments(String s, int start) {
  final args = <String>[];
  var depth = 0;
  var from = start;
  var i = start;
  while (i < s.length) {
    final c = s[i];
    if (c == "'" || c == '"') {
      i = _endOfString(s, i);
      continue;
    }
    if (c == '(' || c == '[' || c == '{') depth++;
    if (c == ')' || c == ']' || c == '}') {
      if (depth == 0) {
        args.add(s.substring(from, i));
        break;
      }
      depth--;
    }
    if (c == ',' && depth == 0) {
      args.add(s.substring(from, i));
      from = i + 1;
    }
    i++;
  }
  return args.where((a) => a.trim().isNotEmpty).toList();
}

/// Where the string starting at [i] ends: its closing quote, past escapes
/// and the strings inside its `${}`. Raw strings have no escapes.
int _endOfString(String s, int i) {
  final raw = i > 0 && s[i - 1] == 'r';
  final quote = s[i];
  i++;
  while (i < s.length && s[i] != quote) {
    if (!raw && s[i] == r'\') {
      i += 2;
      continue;
    }
    if (!raw && s.startsWith(r'${', i)) {
      var depth = 0;
      while (i < s.length) {
        if (s[i] == "'" || s[i] == '"') {
          i = _endOfString(s, i);
          continue;
        }
        if (s[i] == '{') depth++;
        if (s[i] == '}' && --depth == 0) break;
        i++;
      }
    }
    i++;
  }
  return i + 1;
}

/// The values put in by [arg], if it is only strings side by side (raw
/// strings put in none); null if it is anything else.
List<String>? _strings(String arg) {
  final values = <String>[];
  var i = 0;
  while (i < arg.length) {
    if (arg[i].trim().isEmpty) {
      i++;
      continue;
    }
    final raw = arg[i] == 'r';
    final start = raw ? i + 1 : i;
    if (start >= arg.length || (arg[start] != "'" && arg[start] != '"')) {
      return null;
    }
    final end = _endOfString(arg, start);
    if (!raw) {
      final body = arg.substring(start + 1, end - 1);
      values.addAll(
        RegExp(r'(?<!\\)\$(\{[^}]*(?:\{[^}]*\}[^}]*)*\}|\w+)')
            .allMatches(body)
            .map((m) => m.group(0)!),
      );
    }
    i = end;
  }
  return values;
}

void main() {
  test('the error messages of the app put in only checked values', () {
    final unchecked = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.endsWith('.g.dart')) continue;
      for (final problem in problems(file.readAsStringSync())) {
        unchecked.add('${file.path}: $problem');
      }
    }
    expect(
      unchecked,
      isEmpty,
      reason:
          'These messages go in problem reports: write them as plain '
          'strings, check that the values they put in say nothing of the '
          'student, then add them to `checked`.',
    );
  });

  group('finds', () {
    test('a value not checked', () {
      expect(problems(r"StateError('No row for $name')"), hasLength(1));
    });

    test('a message that is not a string', () {
      expect(problems('StateError(message)'), hasLength(1));
      expect(problems("FormatException('a' + name)"), hasLength(1));
    });

    test('a value after an escaped quote, or in the second string', () {
      expect(problems(r"StateError('student\'s $name')"), hasLength(1));
      expect(problems("StateError('a '\n  '\${s.name}')"), hasLength(1));
    });

    test('the name and the message of an ArgumentError, not its value', () {
      expect(problems(r"ArgumentError.value(url, 'url', 'Bad')"), isEmpty);
      expect(
        problems(r"ArgumentError.value(url, 'url', 'Bad $who')"),
        hasLength(1),
      );
      expect(problems(r"ArgumentError('Bad $who')"), hasLength(1));
      expect(problems(r"RangeError('Bad $who')"), hasLength(1));
    });

    test('nothing in checked values, raw strings and plain messages', () {
      expect(
        problems(r"StateError('Page returned ${response.statusCode}')"),
        isEmpty,
      );
      expect(
        problems(
          "FormatException(\n  'Unknown, known columns: '\n"
          "  '\${knownColumns(headers, _eventColumns)}',\n)",
        ),
        isEmpty,
      );
      expect(problems(r"StateError(r'costs $5')"), isEmpty);
      expect(problems("const FormatException('Not a JWT')"), isEmpty);
    });
  });
}
