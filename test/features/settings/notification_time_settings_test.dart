import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/app/widgets/panel_row.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/notification_settings_repository.dart';
import 'package:alambic/domain/notifications/notification_guards.dart';
import 'package:alambic/domain/notifications/notification_mode.dart';
import 'package:alambic/domain/notifications/notification_time_kind.dart';
import 'package:alambic/domain/notifications/notification_time_settings.dart';
import 'package:alambic/domain/scheduling/clock_time.dart';
import 'package:alambic/features/settings/notification_mode_screen.dart';
import 'package:alambic/features/settings/notification_time_screen.dart';

import '../../support/screen_harness.dart';
import '../../support/sample_data.dart';
import '../../support/test_database.dart';
import '../../support/test_screen.dart';

void main() {
  late AlambicDatabase database;

  setUp(() => database = openTestDatabase());
  tearDown(() => closeTestDatabase(database));

  /// The switch of the row titled [title].
  Finder switchOf(String title) => find.descendant(
    of: find.widgetWithText(PanelRow, title),
    matching: find.byType(Switch),
  );

  Future<NotificationTimeSettings?> stored(WidgetTester tester) =>
      tester.runAsync(
        () =>
            NotificationSettingsRepository(database)
                .loadNotificationTimeSettings(),
      );

  Future<NotificationGuards?> storedGuards(WidgetTester tester) => tester
      .runAsync(() => NotificationSettingsRepository(database).loadGuards());

  testScreen('the schedule switches to a time range, dark theme', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const NotificationTimeScreen(),
      brightness: Brightness.dark,
      overrides: screenOverrides(database, sampleNow),
    );
    await captureShot(
      tester,
      find.byType(NotificationTimeScreen),
      'schedule_fixed_dark',
    );
    await expectNoOverflow(tester);
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.notificationTimeRange));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(
      (await stored(tester))!.scheduleKind,
      NotificationTimeKind.timeRange,
    );
    await captureShot(
      tester,
      find.byType(NotificationTimeScreen),
      'schedule_range_dark',
    );
    await expectNoOverflow(tester);
  });

  testScreen('an end before the start of the range is refused', (tester) async {
    await tester.runAsync(
      () =>
          NotificationSettingsRepository(database).saveNotificationTimeSettings(
            NotificationTimeSettings.defaults.copyWith(
              scheduleKind: NotificationTimeKind.timeRange,
              rangeStart: const ClockTime(9, 0),
              rangeEnd: const ClockTime(10, 0),
            ),
          ),
    );
    await pumpScreen(
      tester,
      const NotificationTimeScreen(),
      overrides: screenOverrides(database, sampleNow),
    );
    Future<void> pickEnd(String hour) async {
      await tester.tap(find.text(l10n.notificationTimeRangeEnd));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, hour);
      await tester.enterText(find.byType(TextField).last, '00');
      await tester.tap(find.text('OK'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }

    // The picked hours read the same with a 12-hour or a 24-hour picker:
    // the range sits in the morning.
    await pickEnd('8');
    expect(
      find.text('The end of the range cannot come before its start.'),
      findsOneWidget,
    );
    expect((await stored(tester))!.rangeEnd, const ClockTime(10, 0));

    await pickEnd('11');
    expect((await stored(tester))!.rangeEnd, const ClockTime(11, 0));
  });

  testScreen('the quiet hours are turned on from the schedule', (tester) async {
    await pumpScreen(
      tester,
      const NotificationTimeScreen(),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.text(l10n.guardsQuietFrom), findsNothing);
    await tester.runAsync(() async {
      await tester.tap(find.byType(Switch));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect((await storedGuards(tester))!.quietHoursEnabled, isTrue);
    expect(find.text(l10n.guardsQuietFrom), findsOneWidget);
  });

  testScreen('a reminder time inside the quiet hours is flagged', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final repository = NotificationSettingsRepository(database);
      await repository.saveGuards(
        NotificationGuards.defaults.copyWith(quietHoursEnabled: true),
      );
      await repository.saveNotificationTimeSettings(
        NotificationTimeSettings.defaults.copyWith(
          fixedTime: const ClockTime(7, 0),
        ),
      );
    });
    await pumpScreen(
      tester,
      const NotificationTimeScreen(),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(
      find.text(
        '07:00 falls in Do not disturb: notifications arrive at 08:00.',
      ),
      findsOneWidget,
    );
    await captureShot(
      tester,
      find.byType(NotificationTimeScreen),
      'schedule_quiet_warning',
    );

    // Noon is outside them, and so is a schedule with the quiet hours off.
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.notificationTimeFixedTime));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '9');
    await tester.enterText(find.byType(TextField).last, '00');
    await tester.tap(find.text('OK'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('falls in Do not disturb'), findsNothing);
  });

  testScreen('the auto grouping is turned off from the notification mode', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const NotificationModeScreen(),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.text(l10n.guardsAutoGroupThreshold), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(switchOf(l10n.guardsAutoGroup));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect((await storedGuards(tester))!.autoGroupEnabled, isFalse);
    expect(find.text(l10n.guardsAutoGroupThreshold), findsNothing);
  });

  testScreen('the grouped reminder says its cards can be chained, and '
      'hides the auto grouping', (tester) async {
    await pumpScreen(
      tester,
      const NotificationModeScreen(),
      brightness: Brightness.dark,
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.text(l10n.notificationModeGroupedHint), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.notificationModeGrouped));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    final timeSettings = (await stored(tester))!;
    expect(timeSettings.notificationMode, NotificationMode.grouped);
    expect(find.text(l10n.guardsAutoGroup), findsNothing);
    expect(find.text(l10n.notificationMixGroups), findsOneWidget);
    await captureShot(
      tester,
      find.byType(NotificationModeScreen),
      'notification_mode_dark',
    );
    await expectNoOverflow(tester);
  });

  testScreen('the groups are mixed from the notification mode', (tester) async {
    await pumpScreen(
      tester,
      const NotificationModeScreen(),
      overrides: screenOverrides(database, sampleNow),
    );
    expect((await stored(tester))!.mixGroups, isFalse);
    await tester.runAsync(() async {
      await tester.tap(switchOf(l10n.notificationMixGroups));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect((await stored(tester))!.mixGroups, isTrue);
  });
}
