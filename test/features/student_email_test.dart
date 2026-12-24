import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/models/student_email.dart';

import '../fakes/fake_credential_store.dart';
import '../fakes/fake_unimi_data_source.dart';
import '../widget_test.dart' show app;

void main() {
  test('the address is made from the name, or from a student address', () {
    const whole = 'mario.rossi@studenti.unimi.it';
    expect(studentEmail('mario.rossi'), whole);
    expect(studentEmail(' mario.rossi@studenti.unimi.it '), whole);
    expect(studentEmail('mario.rossi@Studenti.unimi.it'), whole);
    expect(studentEmail('mario.rossi@stu'), whole);
    for (final wrong in [
      '',
      '@studenti.unimi.it',
      'mario rossi',
      'mario.rossi@unimi.it',
      'mario.rossi@gmail.com',
      'mario@studenti.unimi.it@unimi.it',
      'mario@finto-studenti.unimi.it',
    ]) {
      expect(studentEmail(wrong), isNull, reason: wrong);
    }
  });

  testWidgets('a student address pasted loses the domain', (tester) async {
    await tester.pumpWidget(app(FakeUnimiDataSource()));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText).first,
      ' Mario.Rossi@STUDENTI.unimi.it ',
    );
    await tester.pumpAndSettle();
    expect(find.text('Mario.Rossi'), findsOneWidget);
    expect(find.text('@studenti.unimi.it'), findsOneWidget);
    expect(find.text(studentsOnlyMessage), findsNothing);
  });

  testWidgets('another address is refused before any login', (tester) async {
    final source = FakeUnimiDataSource();
    await tester.pumpWidget(app(source));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText).first,
      'anna.bianchi@unimi.it',
    );
    await tester.enterText(find.byType(EditableText).at(1), 'password1');
    await tester.pumpAndSettle();
    expect(find.text(studentsOnlyMessage), findsOneWidget);
    await tester.ensureVisible(find.text('Accedi'));
    await tester.tap(find.text('Accedi'));
    await tester.pumpAndSettle();
    expect(source.loginCount, 0);
  });

  testWidgets('saved credentials of others are forgotten', (tester) async {
    final source = FakeUnimiDataSource();
    final credentials = FakeCredentialStore((
      username: 'anna.bianchi@unimi.it',
      password: 'password1',
    ));
    await tester.pumpWidget(app(source, credentials: credentials));
    await tester.pumpAndSettle();
    expect(find.text('Accedi'), findsOneWidget);
    expect(credentials.saved, isNull);
    expect(source.loginCount, 0);
  });

  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(320, 568), 1.6),
    (Size(390, 844), 1.0),
  ]) {
    testWidgets('the login fits $size, text $scale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(app(FakeUnimiDataSource()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('@studenti.unimi.it'), findsOneWidget);
    });
  }
}
