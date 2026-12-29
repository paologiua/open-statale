import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

/// The exam a notification is about.
typedef NotifiedExam = ({String code, String name});

/// A notification for the device to show at a given time.
typedef ExamNotification = ({NotifiedExam exam, DateTime at, String text});

/// Shows notifications about the exams at the time set, also with the app
/// closed. The device keeps them: nothing goes through a server. Replaceable
/// in tests.
abstract interface class ExamNotifier {
  /// Asks to show notifications, the first time. Returns whether they may be.
  Future<bool> askPermission();

  /// Puts [notifications] in place of those still to be shown. Without the
  /// permission there are none.
  Future<void> replaceAll(List<ExamNotification> notifications);

  /// Takes away also those already shown.
  Future<void> clear();

  /// The exams of the notifications tapped, also of the one that opened the
  /// app. To be listened to once.
  Stream<NotifiedExam> get taps;
}

class LocalExamNotifier implements ExamNotifier {
  LocalExamNotifier();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<NotifiedExam>();

  /// One change at a time, or two could mix their notifications.
  Future<void> _last = Future.value();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'exam_registrations',
      'Iscrizioni agli appelli',
      channelDescription:
          'Quando aprono e quando stanno per chiudere le iscrizioni agli '
          'appelli con la campanella.',
    ),
    iOS: DarwinNotificationDetails(),
  );

  late final Future<void> _ready = _start();

  Future<void> _start() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // The permission is asked when the first bell is lit.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) => _tapped(response.payload),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch != null && launch.didNotificationLaunchApp) {
      _tapped(launch.notificationResponse?.payload);
    }
  }

  void _tapped(String? payload) {
    final exam = examOfPayload(payload);
    if (exam != null) _taps.add(exam);
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation();

  @override
  Stream<NotifiedExam> get taps {
    // Without them there is nothing to tap.
    unawaited(_ready.catchError((_) {}));
    return _taps.stream;
  }

  @override
  Future<bool> askPermission() async {
    await _ready;
    return await _ios?.requestPermissions(alert: true, sound: true) ??
        await _android?.requestNotificationsPermission() ??
        false;
  }

  Future<bool> _allowed() async =>
      (await _ios?.checkPermissions())?.isEnabled ??
      await _android?.areNotificationsEnabled() ??
      false;

  @override
  Future<void> replaceAll(List<ExamNotification> notifications) =>
      _inTurn(() async {
        await _plugin.cancelAllPendingNotifications();
        if (!await _allowed()) return;
        for (final (i, notification) in notifications.indexed) {
          await _plugin.zonedSchedule(
            id: i,
            body: notification.text,
            // A moment, the same whatever the zone it is written in.
            scheduledDate: tz.TZDateTime.from(notification.at, tz.UTC),
            notificationDetails: _details,
            // Some minutes later is fine: exact alarms need a permission.
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: payloadOf(notification.exam),
          );
        }
      });

  @override
  Future<void> clear() => _inTurn(_plugin.cancelAll);

  Future<void> _inTurn(Future<void> Function() change) {
    final done = _last.then((_) => _ready).then((_) => change());
    _last = done.catchError((_) {});
    return done;
  }
}

/// [exam] as kept in its notification.
@visibleForTesting
String payloadOf(NotifiedExam exam) => jsonEncode([exam.code, exam.name]);

/// Null if [payload] isn't from [payloadOf].
@visibleForTesting
NotifiedExam? examOfPayload(String? payload) {
  try {
    if (jsonDecode(payload ?? '') case [final String code, final String name]) {
      return (code: code, name: name);
    }
  } on FormatException {
    // Not one of ours.
  }
  return null;
}

// Declared by hand like favoriteLibrariesStoreProvider.
final examNotifierProvider = Provider<ExamNotifier>(
  (ref) => LocalExamNotifier(),
);
