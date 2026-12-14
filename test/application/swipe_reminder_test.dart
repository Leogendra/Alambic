import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/notifications/group_reminder_key.dart';
import 'package:alambic/application/notifications/guard_providers.dart';
import 'package:alambic/application/notifications/notification_action.dart';
import 'package:alambic/application/notifications/notification_providers.dart';
import 'package:alambic/application/notifications/review_notification_key.dart';
import 'package:alambic/application/reviews/review_providers.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/notification_settings_repository.dart';
import 'package:alambic/domain/notifications/notification_guards.dart';
import 'package:alambic/domain/notifications/notification_mode.dart';
import 'package:alambic/domain/reviews/review_outcome.dart';
import 'package:alambic/domain/reviews/review_source.dart';

import '../support/fake_notifications.dart';
import '../support/fixed_clock.dart';
import '../support/sample_data.dart';
import '../support/test_database.dart';

void main() {
  late AlambicDatabase database;
  late NotificationHarness harness;
  late int capitals;
  late ReviewNotificationKey mongolia;

  setUp(() async {
    database = openTestDatabase();
    harness = NotificationHarness(database, FixedClock(sampleNow));
    capitals = await seedSampleData(SampleServices(database, harness.clock));
    mongolia = ReviewNotificationKey(
      cardId: (await CardRepository(database).getCardsOfGroup(capitals))
          .first
          .id,
    );
    // The seven cards due at noon are notified one by one.
    await NotificationSettingsRepository(
      database,
    ).saveGuards(NotificationGuards.defaults.copyWith(autoGroupEnabled: false));
  });

  tearDown(() async {
    harness.dispose();
    await database.close();
  });

  Future<void> dispatchAt(DateTime now) async {
    harness.clock.now = now;
    await harness.read(notificationDispatcherProvider).dispatchDue();
  }

  Future<void> remindAfter(Duration? delay) => harness
      .read(notificationSettingsServiceProvider)
      .setSwipeReminderDelay(delay);

  /// The user swipes away the notification of [key] at [now].
  Future<void> swipe(ReviewNotificationKey key, DateTime now) async {
    harness.clock.now = now;
    harness.presenter.prompts.remove(key);
    await harness.read(swipeRemindersProvider).cardSwiped(key);
  }

  test('off by default, a swiped card waits for the next day', () async {
    expect(
      await NotificationSettingsRepository(database).loadSwipeReminderDelay(),
      isNull,
    );
    await dispatchAt(DateTime(2026, 11, 10, 12));
    await swipe(mongolia, DateTime(2026, 11, 10, 12, 30));
    harness.presenter.prompts.clear();
    await dispatchAt(DateTime(2026, 11, 10, 23));
    expect(harness.presenter.prompts, isEmpty);
    await dispatchAt(DateTime(2026, 11, 11, 12));
    expect(harness.presenter.prompts.keys, contains(mongolia));
  });

  test(
    'a swiped card comes back after the delay, alone, at each swipe',
    () async {
      await remindAfter(const Duration(hours: 1));
      await dispatchAt(DateTime(2026, 11, 10, 12));
      harness.presenter.prompts.clear();
      await swipe(mongolia, DateTime(2026, 11, 10, 12, 30));
      expect(
        harness.alarms.scheduled.values,
        contains(DateTime(2026, 11, 10, 13, 30)),
      );

      await dispatchAt(DateTime(2026, 11, 10, 13, 30));
      expect(harness.presenter.prompts.keys, [mongolia]);
      expect(harness.presenter.prompts[mongolia]!.alert, isTrue);
      harness.presenter.prompts.clear();
      await dispatchAt(DateTime(2026, 11, 10, 13, 31));
      expect(harness.presenter.prompts, isEmpty);

      await swipe(mongolia, DateTime(2026, 11, 10, 14));
      await dispatchAt(DateTime(2026, 11, 10, 15));
      expect(harness.presenter.prompts.keys, [mongolia]);
    },
  );

  test('a swipe changes neither the step nor the due date', () async {
    await remindAfter(const Duration(hours: 1));
    await dispatchAt(DateTime(2026, 11, 10, 12));
    final before = await CardRepository(database).getCard(mongolia.cardId);
    await swipe(mongolia, DateTime(2026, 11, 10, 12, 30));
    final after = await CardRepository(database).getCard(mongolia.cardId);
    expect(after.step, before.step);
    expect(after.dueAt, before.dueAt);
  });

  test('a card answered in the app before its reminder is not notified '
      'again', () async {
    await remindAfter(const Duration(hours: 1));
    await dispatchAt(DateTime(2026, 11, 10, 12));
    await swipe(mongolia, DateTime(2026, 11, 10, 12, 30));
    harness.presenter.prompts.clear();
    harness.clock.now = DateTime(2026, 11, 10, 13);
    await harness
        .read(reviewServiceProvider)
        .answer(
          mongolia.cardId,
          ReviewOutcome.correct,
          source: ReviewSource.session,
        );
    await dispatchAt(DateTime(2026, 11, 10, 13, 30));
    expect(harness.presenter.prompts, isEmpty);
  });

  test('a reminder in the quiet hours is dropped for the slot of the next '
      'day', () async {
    await remindAfter(const Duration(hours: 1));
    await NotificationSettingsRepository(database).saveGuards(
      NotificationGuards.defaults.copyWith(
        quietHoursEnabled: true,
        autoGroupEnabled: false,
      ),
    );
    await dispatchAt(DateTime(2026, 11, 10, 12));
    await swipe(mongolia, DateTime(2026, 11, 10, 21, 30));
    harness.presenter.prompts.clear();
    await dispatchAt(DateTime(2026, 11, 11, 8));
    expect(harness.presenter.prompts, isEmpty);
    await dispatchAt(DateTime(2026, 11, 11, 12));
    expect(harness.presenter.prompts.keys, contains(mongolia));
  });

  test('turned off, the reminders already set are dropped', () async {
    await remindAfter(const Duration(hours: 1));
    await dispatchAt(DateTime(2026, 11, 10, 12));
    await swipe(mongolia, DateTime(2026, 11, 10, 12, 30));
    harness.presenter.prompts.clear();
    await remindAfter(null);
    await dispatchAt(DateTime(2026, 11, 10, 13, 30));
    expect(harness.presenter.prompts, isEmpty);
    expect(
      (await CardRepository(database).getCard(mongolia.cardId)).remindAt,
      isNull,
    );
  });

  group('in grouped reminder mode', () {
    setUp(() async {
      final settings = NotificationSettingsRepository(database);
      await settings.saveNotificationTimeSettings(
        (await settings.loadNotificationTimeSettings()).copyWith(
          notificationMode: NotificationMode.grouped,
        ),
      );
      await remindAfter(const Duration(minutes: 30));
    });

    test('a swiped reminder comes back with all its cards', () async {
      final capitalsKey = GroupReminderKey(capitals);
      await dispatchAt(DateTime(2026, 11, 10, 12));
      final count = harness.presenter.groupReminders[capitalsKey]!.count;
      harness.presenter.groupReminders.clear();
      harness.clock.now = DateTime(2026, 11, 10, 12, 10);
      await harness.read(swipeRemindersProvider).reminderSwiped(capitalsKey);

      await dispatchAt(DateTime(2026, 11, 10, 12, 40));
      final reminder = harness.presenter.groupReminders[capitalsKey]!;
      expect(reminder.count, count);
      expect(reminder.alert, isTrue);
      expect(harness.presenter.groupReminders, hasLength(1));
    });

    test('a swiped chained card brings back every card left in its '
        'reminder', () async {
      final capitalsKey = GroupReminderKey(capitals);
      await dispatchAt(DateTime(2026, 11, 10, 12));
      final count = harness.presenter.groupReminders[capitalsKey]!.count;
      await harness
          .read(notificationActionHandlerProvider)
          .handleGroup(capitalsKey, NotificationAction.start);
      final chained = harness.presenter.prompts.keys.single;
      harness.presenter.groupReminders.clear();
      await swipe(chained, DateTime(2026, 11, 10, 12, 10));

      await dispatchAt(DateTime(2026, 11, 10, 12, 40));
      expect(harness.presenter.groupReminders[capitalsKey]!.count, count);
    });
  });
}
