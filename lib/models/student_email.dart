import 'package:flutter/services.dart';

/// For now the app is only for students, who all have an address here.
const studentDomain = 'studenti.unimi.it';

const studentsOnlyMessage =
    'Per ora openStatale è solo per gli studenti: usa l\'email '
    '@$studentDomain.';

/// The login was tried with an address that is not a student's.
class NotAStudentException implements Exception {
  const NotAStudentException();
}

bool isStudentEmail(String email) =>
    email.trim().toLowerCase().endsWith('@$studentDomain');

/// The whole address from what is typed before the fixed domain. An address
/// typed in full is fine too, even if not up to the end. Null if there is no
/// name, or the domain is another one.
String? studentEmail(String typed) => studentEmailError(typed) == null
    ? '${typed.trim().split('@').first}@$studentDomain'
    : null;

/// What is wrong with [typed], to show below the field.
String? studentEmailError(String typed) {
  final [name, ...rest] = typed.trim().split('@');
  if (rest.length > 1 ||
      (rest.length == 1 && !studentDomain.startsWith(rest[0].toLowerCase()))) {
    return studentsOnlyMessage;
  }
  if (name.isEmpty || name.contains(RegExp(r'\s'))) {
    return 'Inserisci nome.cognome, come nella tua email di Ateneo.';
  }
  return null;
}

/// Takes the domain off an address pasted, filled in by a password manager
/// or typed in full: the field already shows it.
class StudentEmailFormatter extends TextInputFormatter {
  const StudentEmailFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!isStudentEmail(newValue.text)) return newValue;
    final text = newValue.text.trim();
    final name = text.substring(0, text.length - studentDomain.length - 1);
    return TextEditingValue(
      text: name,
      selection: TextSelection.collapsed(offset: name.length),
    );
  }
}
