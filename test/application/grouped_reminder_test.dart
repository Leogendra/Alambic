import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/notifications/group_reminder_key.dart';
import 'package:alambic/application/notifications/guard_providers.dart';
import 'package:alambic/application/notifications/notification_action.dart';
import 'package:alambic/application/notifications/notification_providers.dart';
import 'package:alambic/application/notifications/review_notification_key.dart';
import 'package:alambic/application/notifications/review_prompt.dart';
import 'package:alambic/application/reviews/review_providers.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/notification_settings_repository.dart';
import 'package:alambic/domain/notifications/notification_guards.dart';
import 'package:alambic/domain/notifications/notification_mode.dart';
import 'package:alambic/domain/notifications/notification_order.dart';
import 'package:alambic/domain/reviews/review_outcome.dart';
import 'package:alambic/domain/reviews/review_source.dart';

import '../support/fake_notifications.dart';
import '../support/fixed_clock.dart';
import '../support/sample_data.dart';
import '../support/test_database.dart';

void main() {
  late AlambicDatabase database;
  late NotificationHarness harness;
  late GroupReminderKey capitals;

  setUp(() async {
    database = openTestDatabase();
    harness = NotificationHarness(database, FixedClock(sampleNow));
    capitals = GroupReminderKey(
      await seedSampleData(SampleServices(database, harness.clock)),
    );
  });

  tearDown(() async {
    harness.dispose();
    await database.close();
  });

  /// Switches the app to grouped reminders, the groups mixed or not.
  Future<void> groupReminders({bool mixGroups = false}) async {
    final settings = NotificationSettingsRepository(database);
    await settings.saveNotificationTimeSettings(
      (await settings.loadNotificationTimeSettings()).copyWith(
        notificationMode: NotificationMode.grouped,
        mixGroups: mixGroups,
      ),
    );
  }

  /// The ids of the cards due at the sample noon, of the group [groupId] or
  /// of every group, in the order of the day.
  Future<List<int>> dueInOrder({int? groupId, bool mixGroups = false}) async {
    final cards = groupId == null
        ? await CardRepository(database).getAll()
        : await CardRepository(database).getCardsOfGroup(groupId);
    return [
      for (final card in NotificationOrder.sort(
        cards.where((card) => card.dueAt == DateTime(2026, 11, 10, 12)),
        day: DateTime(2026, 11, 10),
        mixGroups: mixGroups,
      ))
        card.id,
    ];
  }

  Future<void> dispatchAt(DateTime now) async {
    harness.clock.now = now;
    await harness.read(notificationDispatcherProvider).dispatchDue();
  }

  NotificationActionHandlerTester handler() =>
      NotificationActionHandlerTester(harness);

  test('announces the due cards of a group in a single reminder', () async {
    await groupReminders();
    await dispatchAt(DateTime(2026, 11, 10, 12));
    final reminder = harness.presenter.groupReminders[capitals]!;
    expect(reminder.groups.single.name, 'Capitals');
    expect(reminder.count, 4);
    expect(reminder.alert, isTrue);
    // Every group has its reminder, no card is notified on its own.
    expect(harness.presenter.groupReminders, hasLength(3));
    expect(harness.presenter.prompts, isEmpty);
  });

  test('the auto grouping leaves the reminders of the groups alone', () async {
    await NotificationSettingsRepository(
      database,
    ).saveGuards(NotificationGuards.defaults.copyWith(autoGroupThreshold: 1));
    await groupReminders();
    await dispatchAt(DateTime(2026, 11, 10, 12));
    expect(
      harness.presenter.groupReminders.keys,
      unorderedEquals([
        for (final groupId in {
          for (final card in await CardRepository(database).getAll())
            if (card.dueAt == DateTime(2026, 11, 10, 12)) card.groupId,
        })
          GroupReminderKey(groupId),
      ]),
    );
  });

  test('refreshes the count after an answer in the app, then closes', () async {
    await groupReminders();
    await dispatchAt(DateTime(2026, 11, 10, 12));
    final due = [
      for (final card in await CardRepository(
        database,
      ).getCardsOfGroup(capitals.groupId!))
        if (card.dueAt == DateTime(2026, 11, 10, 12)) card,
    ];
    expect(due, hasLength(4));
    for (final (index, item) in due.indexed) {
      await harness
          .read(reviewServiceProvider)
          .answer(item.id, ReviewOutcome.correct, source: ReviewSource.session);
      if (index < 3) {
        expect(harness.presenter.groupReminders[capitals]!.count, 3 - index);
        expect(harness.presenter.groupReminders[capitals]!.alert, isFalse);
      }
    }
    expect(harness.presenter.groupReminders, isNot(contains(capitals)));
  });

  group('chained in the notification', () {
    setUp(() async {
      await groupReminders();
      await dispatchAt(DateTime(2026, 11, 10, 12));
    });

    test('offers to start, then asks each card in turn, in the order of the '
        'day', () async {
      final order = await dueInOrder(groupId: capitals.groupId);
      await handler().start(capitals);
      expect(harness.presenter.groupReminders, isNot(contains(capitals)));
      final first = handler().chained(capitals);
      expect(first.chainRemaining, 4);
      await handler().answer(first.key, NotificationAction.correct);
      final second = handler().chained(capitals);
      expect(second.chainRemaining, 3);
      // "Reveal" keeps the card and its count, then its answer moves on.
      await handler().answer(second.key, NotificationAction.reveal);
      final revealed = handler().chained(capitals);
      expect(revealed.isRevealed, isTrue);
      expect(revealed.answer, second.answer);
      expect(revealed.chainRemaining, 3);
      await handler().answer(second.key, NotificationAction.hide);
      expect(handler().chained(capitals).isRevealed, isFalse);
      expect(handler().chained(capitals).chainRemaining, 3);
      await handler().answer(second.key, NotificationAction.again);
      final third = handler().chained(capitals);
      expect(third.isRevealed, isFalse);
      expect(third.chainRemaining, 2);
      await handler().answer(third.key, NotificationAction.correct);
      final fourth = handler().chained(capitals);
      await handler().answer(fourth.key, NotificationAction.correct);
      expect([
        for (final prompt in [first, second, third, fourth]) prompt.key.cardId,
      ], order);
      expect(
        harness.presenter.prompts.keys.where((key) => key.chain == capitals),
        isEmpty,
      );
      expect(harness.presenter.groupReminders, isNot(contains(capitals)));
    });

    test('a chained card answered in the app gives way to the next', () async {
      final order = await dueInOrder(groupId: capitals.groupId);
      await handler().start(capitals);
      final first = handler().chained(capitals);
      await harness
          .read(reviewServiceProvider)
          .answer(
            first.key.cardId,
            ReviewOutcome.correct,
            source: ReviewSource.session,
          );
      expect(handler().chained(capitals).key.cardId, order[1]);
    });
  });

  group('the groups mixed', () {
    const all = GroupReminderKey.all();

    setUp(() async {
      await groupReminders(mixGroups: true);
      await dispatchAt(DateTime(2026, 11, 10, 12));
    });

    test('a single reminder gathers the due cards of every group', () {
      expect(harness.presenter.groupReminders.keys, [all]);
      final reminder = harness.presenter.groupReminders[all]!;
      expect(reminder.count, 7);
      expect(reminder.groups, hasLength(3));
      expect(harness.presenter.prompts, isEmpty);
    });

    test('its chain mixes the cards of every group', () async {
      final order = await dueInOrder(mixGroups: true);
      await handler().start(all);
      final asked = <int>[];
      for (var remaining = 7; remaining > 0; remaining--) {
        final card = handler().chained(all);
        expect(card.chainRemaining, remaining);
        asked.add(card.key.cardId);
        await handler().answer(card.key, NotificationAction.correct);
      }
      expect(asked, order);
      expect(harness.presenter.groupReminders, isEmpty);
    });

    test('kept apart again, the reminder of every group closes', () async {
      final settings = NotificationSettingsRepository(database);
      await harness
          .read(notificationSettingsServiceProvider)
          .saveNotificationTimeSettings(
            (await settings.loadNotificationTimeSettings()).copyWith(
              mixGroups: false,
            ),
          );
      expect(harness.presenter.groupReminders, isEmpty);
    });
  });
}

/// Presses the buttons of the fake notifications.
class NotificationActionHandlerTester {
  NotificationActionHandlerTester(this.harness);

  final NotificationHarness harness;

  Future<void> start(GroupReminderKey key) => harness
      .read(notificationActionHandlerProvider)
      .handleGroup(key, NotificationAction.start);

  Future<void> answer(ReviewNotificationKey key, NotificationAction action) =>
      harness.read(notificationActionHandlerProvider).handle(key, action);

  /// The card currently chained in the reminder of [key].
  ReviewPrompt chained(GroupReminderKey key) => harness
      .presenter
      .prompts
      .entries
      .singleWhere((entry) => entry.key.chain == key)
      .value;
}
