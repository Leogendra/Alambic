import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/notifications/notification_providers.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/notification_settings_repository.dart';
import 'package:alambic/features/settings/notification_settings_screen.dart';

import '../../support/fake_notifications.dart';
import '../../support/screen_harness.dart';
import '../../support/sample_data.dart';
import '../../support/test_database.dart';
import '../../support/test_screen.dart';

void main() {
  late AlambicDatabase database;

  setUp(() => database = openTestDatabase());
  tearDown(() => closeTestDatabase(database));

  Future<Duration?> stored(WidgetTester tester) async =>
      tester.runAsync<Duration?>(
        () => NotificationSettingsRepository(database).loadSwipeReminderDelay(),
      );

  testScreen('"Remind after a swipe" is off by default and sets its delay', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const NotificationSettingsScreen(),
      overrides: [
        ...screenOverrides(database, sampleNow),
        alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
        notificationPresenterProvider.overrideWithValue(FakePresenter()),
      ],
    );
    expect(find.text(l10n.swipeReminderHint), findsOneWidget);
    expect(find.text(l10n.swipeReminderOff), findsOneWidget);
    await captureShot(
      tester,
      find.byType(NotificationSettingsScreen),
      'notifications_swipe_reminder',
    );
    await expectNoOverflow(tester);

    await tester.tap(find.text(l10n.swipeReminderTitle));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.intervalHours(1)));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(await stored(tester), const Duration(hours: 1));
    expect(find.text(l10n.intervalHours(1)), findsOneWidget);
  });
}
