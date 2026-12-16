import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:logging/logging.dart';
import 'package:truce_calendar/truce_calendar.dart' show ItemKind;
import 'package:truce_calendar_alerts/truce_calendar_alerts.dart';
import 'package:truce_core/truce_core.dart';
import 'package:truce_editor/alerts/alert_style.dart';
import 'package:truce_editor/common/time_texts.dart';
import 'package:truce_editor/platform/alert_notifications.dart';
import 'package:truce_editor/platform/android/android_ringer.dart';

/// An event's alert titled [title] that rings at [at].
PlannedAlert _alert(String title, DateTime at) => PlannedAlert(
  id: 'test:a/work.ics|$title',
  file: (folder: const FolderId('test', 'a'), path: RelPath.parse('work.ics')!),
  at: at.toUtc(),
  title: title,
  kind: ItemKind.event,
  uid: title,
  start: at,
  end: at.add(const Duration(hours: 1)),
);

/// Runs on an Android device or emulator only (the Android tests
/// workflow); elsewhere every test is skipped.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  if (!Platform.isAndroid) return;
  // Why the system refused an alert shows in the test's output.
  Logger.root.onRecord.listen((record) => debugPrint('$record'));

  late AlertNotifications notifications;
  FlutterLocalNotificationsPlugin plugin() => notifications.plugin;

  AndroidRinger ringer(AlertStyle style) => AndroidRinger(
    notifications,
    () => TimeTexts(locale: 'en', use24Hour: true),
    style: () => style,
    now: DateTime.now,
  );

  // As the app does at its start, for the alerts' time texts.
  setUpAll(initializeDateFormatting);

  setUp(() async {
    notifications = AlertNotifications();
    await notifications.ready;
    await plugin().cancelAll();
  });

  tearDown(() => plugin().cancelAll());

  /// Waits up to [within] for the notification numbered [number] to show.
  Future<bool> shows(int number, {required Duration within}) async {
    final until = DateTime.now().add(within);
    while (DateTime.now().isBefore(until)) {
      final active = await plugin().getActiveNotifications();
      if (active.any((shown) => shown.id == number)) return true;
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    return false;
  }

  testWidgets('an alert handed to Android shows at its time', (_) async {
    final at = DateTime.now().add(const Duration(seconds: 10));

    final refused = await ringer(AlertStyle.notification)
        .apply([Ring(1, _alert('Standup', at))]);

    expect(refused, isEmpty);
    final pending = await plugin().pendingNotificationRequests();
    expect([for (final each in pending) each.id], [1]);
    expect(await shows(1, within: const Duration(seconds: 60)), isTrue);
  });

  testWidgets('a silenced alert never shows', (_) async {
    final at = DateTime.now().add(const Duration(seconds: 5));
    final alerts = ringer(AlertStyle.notification);

    await alerts.apply([Ring(2, _alert('Lunch', at))]);
    await alerts.apply([Silence(2)]);

    expect(await plugin().pendingNotificationRequests(), isEmpty);
    expect(await shows(2, within: const Duration(seconds: 15)), isFalse);
  });

  testWidgets('while alerts are off, Android is handed none', (_) async {
    final at = DateTime.now().add(const Duration(minutes: 5));

    final refused = await ringer(AlertStyle.off)
        .apply([Ring(3, _alert('Review', at))]);

    expect(refused, {3});
    expect(await plugin().pendingNotificationRequests(), isEmpty);
  });
}
