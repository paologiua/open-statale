import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The values the app's own error messages put in, which go in problem
/// reports (see `appMessage`). Each was checked to say nothing of the
/// student: a status code, a host, the headings of a table, a public page.
const checked = {
  r'${loginPage.realUri.host}',
  r'${response.statusCode}',
  r'$headers',
  r'$url',
};

void main() {
  test('the error messages of the app put in only checked values', () {
    final thrown = RegExp(
      r'''(?:StateError|FormatException)\(\s*['"]([^'"]*)['"]''',
    );
    final value = RegExp(r'\$\{[^}]+\}|\$\w+');
    final unchecked = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      for (final message in thrown.allMatches(source)) {
        for (final v in value.allMatches(message.group(1)!)) {
          if (!checked.contains(v.group(0))) {
            unchecked.add('${file.path}: ${message.group(0)}');
          }
        }
      }
    }
    expect(
      unchecked,
      isEmpty,
      reason:
          'These messages go in problem reports: check that the values '
          'they put in say nothing of the student, then add them to '
          '`checked`.',
    );
  });
}
