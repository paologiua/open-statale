import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/controllers/app_lock_controller.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/shared/made_with_love.dart';
import 'package:open_statale/features/shell/main_shell.dart';
import 'package:open_statale/services/device_unlocker.dart';

import '../fakes/fake_app_lock.dart';
import '../fakes/fake_credential_store.dart';
import '../fakes/fake_link_opener.dart';
import '../fakes/fake_unimi_data_source.dart';
import '../widget_test.dart' show app;

FakeCredentialStore _remembered() => FakeCredentialStore((
  username: FakeUnimiDataSource.validUsername,
  password: FakeUnimiDataSource.validPassword,
));

void main() {
  late FakeDeviceUnlocker unlocker;
  late FakeAppLockStore lock;
  late FakeCredentialStore credentials;

  setUp(() {
    unlocker = FakeDeviceUnlocker(UnlockMethod.faceId);
    lock = FakeAppLockStore();
    credentials = _remembered();
  });

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      app(
        FakeUnimiDataSource(hasSavedSession: true),
        credentials: credentials,
        unlocker: unlocker,
        lock: lock,
      ),
    );
    await tester.pumpAndSettle();
  }

  AppLockController controller(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MainShell)))
          .read(appLockProvider.notifier);

  testWidgets('asks at the start, and opens when recognised', (tester) async {
    await start(tester);
    expect(unlocker.asked, 1);
    expect(find.text('Tocca per sbloccare'), findsNothing);
    expect(find.text('Ciao,\nMario!'), findsOneWidget);
    expect(lock.saved, isTrue);
  });

  testWidgets('stays locked until recognised', (tester) async {
    unlocker.recognises = false;
    await start(tester);
    expect(find.text('Tocca per sbloccare'), findsOneWidget);
    expect(find.bySemanticsLabel('Profilo'), findsNothing);
    expect(unlocker.asked, 1);

    unlocker.recognises = true;
    await tester.tap(find.text('Tocca per sbloccare'));
    await tester.pumpAndSettle();
    expect(find.text('Tocca per sbloccare'), findsNothing);
    expect(find.bySemanticsLabel('Profilo'), findsOneWidget);
  });

  testWidgets('a tap anywhere asks again', (tester) async {
    unlocker.recognises = false;
    await start(tester);
    await tester.tapAt(const Offset(200, 560));
    await tester.pumpAndSettle();
    expect(unlocker.asked, 2);
    expect(find.text('Tocca per sbloccare'), findsOneWidget);
  });

  testWidgets('after too many tries the lock is still on', (tester) async {
    lock.saved = true;
    unlocker
      ..available = UnlockMethod.passcode
      ..recognises = false;
    await start(tester);
    expect(find.text('Tocca per sbloccare'), findsOneWidget);
  });

  testWidgets('who cannot unlock goes back to the login', (tester) async {
    unlocker.recognises = false;
    await start(tester);
    await tester.tap(find.text('Accedi con la password'));
    await tester.pumpAndSettle();
    expect(find.text('Tocca per sbloccare'), findsNothing);
    expect(find.text('Email di Ateneo'), findsOneWidget);
    expect(credentials.saved, isNull);
  });

  testWidgets('does not ask without "Resta connesso"', (tester) async {
    credentials.saved = null;
    await start(tester);
    expect(unlocker.asked, 0);
    expect(find.text('Ciao,\nMario!'), findsOneWidget);
  });

  testWidgets('does not ask when off, nor without biometrics', (tester) async {
    lock.saved = false;
    await start(tester);
    expect(unlocker.asked, 0);

    await tester.pumpWidget(const SizedBox());
    lock.saved = null;
    unlocker.available = UnlockMethod.passcode;
    await start(tester);
    expect(unlocker.asked, 0);
  });

  testWidgets('asks again only after a while away', (tester) async {
    await start(tester);
    final left = DateTime(2027, 1, 1, 9);
    await controller(tester).leave(left);
    controller(tester).comeBack(left.add(const Duration(minutes: 1)));
    await tester.pumpAndSettle();
    expect(unlocker.asked, 1);

    unlocker.recognises = false;
    await controller(tester).leave(left);
    controller(tester).comeBack(left.add(const Duration(minutes: 6)));
    await tester.pumpAndSettle();
    expect(unlocker.asked, 2);
    expect(find.text('Tocca per sbloccare'), findsOneWidget);
  });

  testWidgets('is turned off from the profile, by the owner only', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.bySemanticsLabel('Profilo'));
    await tester.pumpAndSettle();
    final tile = find.text('Blocco all\'ingresso');
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    expect(find.text('Apri l\'app con Face ID'), findsOneWidget);

    unlocker.recognises = false;
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(lock.saved, isTrue);

    unlocker.recognises = true;
    // On the switch, which leaves the tap to its row.
    await tester.tapAt(tester.getCenter(find.byType(AppSwitch)));
    await tester.pumpAndSettle();
    expect(lock.saved, isFalse);
    expect(unlocker.asked, 3);
  });

  testWidgets('the login says what will be asked', (tester) async {
    await tester.pumpWidget(
      app(FakeUnimiDataSource(), unlocker: unlocker, lock: lock),
    );
    await tester.pumpAndSettle();
    expect(find.text('Per entrare userai Face ID'), findsOneWidget);
  });

  testWidgets('the lock fits a small screen with large text', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    unlocker.recognises = false;
    await start(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Accedi con la password').hitTestable(), findsOneWidget);
  });

  testWidgets('the signature opens GitHub', (tester) async {
    final links = FakeLinkOpener();
    await tester.pumpWidget(app(FakeUnimiDataSource(), links: links));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(MadeWithLove));
    await tester.tap(find.byType(MadeWithLove));
    await tester.pumpAndSettle();
    expect(links.opened, ['https://github.com/paologiua']);
  });
}
