import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/notifications/notification_settings_service.dart';
import 'package:alambic/application/scheduling/ignored_schedule_changes.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/notification_settings_repository.dart';
import 'package:alambic/domain/notifications/notification_mode.dart';
import 'package:alambic/domain/notifications/notification_time_kind.dart';
import 'package:alambic/domain/notifications/notification_time_settings.dart';
import 'package:alambic/domain/reviews/review_outcome.dart';
import 'package:alambic/domain/reviews/review_source.dart';
import 'package:alambic/domain/scheduling/clock_time.dart';
import 'package:alambic/domain/scheduling/daily_slot_move.dart';
import 'package:alambic/domain/scheduling/scheduling_calendar.dart';

import '../support/fixed_clock.dart';
import '../support/sample_data.dart';
import '../support/test_database.dart';

void main() {
  late AlambicDatabase database;
  late FixedClock clock;
  late NotificationSettingsRepository settings;
  late NotificationSettingsService service;

  setUp(() {
    database = openTestDatabase();
    clock = FixedClock(sampleNow);
    settings = NotificationSettingsRepository(database);
    service = NotificationSettingsService(
      settings: settings,
      cards: CardRepository(database),
      slotMove: const DailySlotMove(SchedulingCalendar()),
      clock: clock.call,
      scheduleChangeListener: const IgnoredScheduleChanges(),
    );
  });

  tearDown(() => database.close());

  test('a fresh database notifies one card at a time at 12:00', () async {
    final timeSettings = await settings.loadNotificationTimeSettings();
    expect(timeSettings, NotificationTimeSettings.defaults);
    expect(timeSettings.scheduleKind, NotificationTimeKind.fixedTime);
    expect(timeSettings.fixedTime, const ClockTime(12, 0));
    expect(timeSettings.notificationMode, NotificationMode.perCard);
  });

  test('the onboarding time becomes the fixed time of the app', () async {
    await service.saveNotificationTimeSettings(
      NotificationTimeSettings.defaults.copyWith(
        scheduleKind: NotificationTimeKind.timeRange,
      ),
    );
    await service.setFixedTime(const ClockTime(8, 30));
    final timeSettings = await settings.loadNotificationTimeSettings();
    expect(timeSettings.scheduleKind, NotificationTimeKind.fixedTime);
    expect(timeSettings.fixedTime, const ClockTime(8, 30));
  });

  test('every group takes the schedule of the app', () async {
    final samples = SampleServices(database, clock);
    await service.setFixedTime(const ClockTime(18, 0));
    final capitals = await samples.groups.create('Capitals');
    final cardId = await samples.card('Peru', 'Lima', groupId: capitals);
    await samples.introduceAll(capitals);
    expect(
      (await CardRepository(database).getCard(cardId)).dueAt,
      DateTime(2026, 11, 10, 18),
    );
    await samples.reviews.answer(
      cardId,
      ReviewOutcome.correct,
      source: ReviewSource.session,
    );
    expect(
      (await CardRepository(database).getCard(cardId)).dueAt,
      DateTime(2026, 11, 11, 18),
    );
  });

  test('a new slot moves the due dates set at the old one', () async {
    final samples = SampleServices(database, clock);
    final capitals = await samples.groups.create('Capitals');
    final cardId = await samples.card('Peru', 'Lima', groupId: capitals);
    await samples.introduceAll(capitals);
    await service.saveNotificationTimeSettings(
      NotificationTimeSettings.defaults.copyWith(
        scheduleKind: NotificationTimeKind.timeRange,
        rangeStart: const ClockTime(10, 0),
        rangeEnd: const ClockTime(20, 0),
      ),
    );
    expect(
      (await CardRepository(database).getCard(cardId)).dueAt,
      DateTime(2026, 11, 10, 10),
    );
  });

  test('a range whose end precedes its start is refused', () async {
    final before = await settings.loadNotificationTimeSettings();
    await expectLater(
      service.saveNotificationTimeSettings(
        before.copyWith(
          scheduleKind: NotificationTimeKind.timeRange,
          rangeStart: const ClockTime(18, 0),
          rangeEnd: const ClockTime(9, 0),
        ),
      ),
      throwsArgumentError,
    );
    expect(await settings.loadNotificationTimeSettings(), before);
  });
}
