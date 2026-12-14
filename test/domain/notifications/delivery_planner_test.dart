import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/cards/card_state.dart';
import 'package:alambic/domain/cards/flashcard.dart';
import 'package:alambic/domain/notifications/delivery_planner.dart';
import 'package:alambic/domain/notifications/notification_guards.dart';
import 'package:alambic/domain/notifications/notification_mode.dart';
import 'package:alambic/domain/notifications/notification_order.dart';
import 'package:alambic/domain/notifications/notification_time_kind.dart';
import 'package:alambic/domain/notifications/notification_time_settings.dart';
import 'package:alambic/domain/scheduling/clock_time.dart';
import 'package:alambic/domain/scheduling/scheduling_calendar.dart';

import '../test_cards.dart';

void main() {
  const planner = DeliveryPlanner(SchedulingCalendar());
  const fixed = NotificationTimeSettings.defaults;
  final range = fixed.copyWith(
    scheduleKind: NotificationTimeKind.timeRange,
    rangeStart: const ClockTime(9, 0),
    rangeEnd: const ClockTime(17, 0),
  );

  Flashcard card(
    int id,
    DateTime dueAt, {
    int groupId = 1,
    DateTime? notifiedAt,
    DateTime? remindAt,
  }) => testCard(
    id: id,
    groupId: groupId,
    state: CardState.active,
    step: 1,
    dueAt: dueAt,
    notifiedAt: notifiedAt,
    remindAt: remindAt,
  );

  Map<int, DateTime> plan(
    List<Flashcard> cards, {
    DateTime? now,
    NotificationTimeSettings? timeSettings,
  }) => planner.plan(
    cards,
    now: now ?? DateTime(2026, 11, 10, 8),
    timeSettings: timeSettings ?? range,
  );

  group('a time range', () {
    test('spreads the cards of a day evenly, in the notification order of '
        'the day', () {
      final rangeStart = DateTime(2026, 11, 10, 9);
      final cards = [
        for (final (index, id) in [4, 2, 3, 1, 5, 6].indexed)
          card(id, rangeStart, groupId: index.isEven ? 1 : 2),
      ];
      for (final mixGroups in [false, true]) {
        final moments = plan(
          cards,
          timeSettings: range.copyWith(mixGroups: mixGroups),
        );
        final ordered = NotificationOrder.sort(
          cards,
          day: DateTime(2026, 11, 10),
          mixGroups: mixGroups,
        );
        // 8 hours / 6 = 1 h 20 min.
        expect(
          [for (final card in ordered) moments[card.id]],
          [
            DateTime(2026, 11, 10, 9),
            DateTime(2026, 11, 10, 10, 20),
            DateTime(2026, 11, 10, 11, 40),
            DateTime(2026, 11, 10, 13),
            DateTime(2026, 11, 10, 14, 20),
            DateTime(2026, 11, 10, 15, 40),
          ],
        );
      }
    });

    test('rounds the moments down to the minute', () {
      final rangeStart = DateTime(2026, 11, 10, 9);
      final moments = plan([
        for (final id in [1, 2, 3, 4, 5, 6, 7]) card(id, rangeStart),
      ]);
      // 8 hours / 7 = 1 h 08 min 34 s.
      final sorted = moments.values.toList()..sort();
      expect(sorted[1], DateTime(2026, 11, 10, 10, 8));
      expect(sorted[6], DateTime(2026, 11, 10, 15, 51));
    });

    test('spreads each day on its own', () {
      final moments = plan([
        card(1, DateTime(2026, 11, 10, 9)),
        card(2, DateTime(2026, 11, 10, 9)),
        card(3, DateTime(2026, 11, 11, 9)),
      ]);
      expect(
        {moments[1], moments[2]},
        {DateTime(2026, 11, 10, 9), DateTime(2026, 11, 10, 13)},
      );
      expect(moments[3], DateTime(2026, 11, 11, 9));
    });

    test('leaves a sub-day due moment alone', () {
      final moments = plan([
        card(1, DateTime(2026, 11, 10, 15, 17)),
        card(2, DateTime(2026, 11, 10, 9)),
      ]);
      expect(moments, {
        1: DateTime(2026, 11, 10, 15, 17),
        2: DateTime(2026, 11, 10, 9),
      });
    });

    test('keeps the grouped reminders at its start', () {
      final moments = plan(
        [
          card(1, DateTime(2026, 11, 10, 9)),
          card(2, DateTime(2026, 11, 10, 9)),
        ],
        timeSettings: range.copyWith(
          notificationMode: NotificationMode.grouped,
        ),
      );
      expect(moments, {
        1: DateTime(2026, 11, 10, 9),
        2: DateTime(2026, 11, 10, 9),
      });
    });
  });

  test('a fixed time notifies at the due date', () {
    final noon = DateTime(2026, 11, 10, 12);
    final moments = plan([card(1, noon), card(2, noon)], timeSettings: fixed);
    expect(moments, {1: noon, 2: noon});
  });

  group('a direction still due from an earlier day', () {
    test('is notified again today, at the daily slot', () {
      final moments = plan(
        [
          card(1, DateTime(2026, 11, 9, 12)),
          card(2, DateTime(2026, 11, 2, 12)),
          card(3, DateTime(2026, 11, 9, 15, 17)),
          card(4, DateTime(2026, 11, 10, 18)),
        ],
        now: DateTime(2026, 11, 10, 8),
        timeSettings: fixed,
      );
      expect(moments, {
        1: DateTime(2026, 11, 10, 12),
        2: DateTime(2026, 11, 10, 12),
        3: DateTime(2026, 11, 10, 12),
        4: DateTime(2026, 11, 10, 18),
      });
    });

    test('shares the time range of the day with the cards due today', () {
      final moments = plan([
        card(1, DateTime(2026, 11, 9, 9)),
        card(2, DateTime(2026, 11, 10, 9)),
      ], now: DateTime(2026, 11, 10, 8));
      expect(
        {moments[1], moments[2]},
        {DateTime(2026, 11, 10, 9), DateTime(2026, 11, 10, 13)},
      );
    });
  });

  group('quiet hours', () {
    final guards = NotificationGuards.defaults.copyWith(
      quietHoursEnabled: true,
    );

    Map<int, DateTime> guarded(List<Flashcard> cards, DateTime now) =>
        planner.plan(cards, now: now, timeSettings: fixed, guards: guards);

    test('move a notification falling inside to their end', () {
      final moments = guarded([
        card(1, DateTime(2026, 11, 10, 23, 10)),
        card(2, DateTime(2026, 11, 11, 2, 30)),
        card(3, DateTime(2026, 11, 11, 7, 59)),
        card(4, DateTime(2026, 11, 10, 21, 59)),
      ], DateTime(2026, 11, 10, 21));
      expect(moments, {
        1: DateTime(2026, 11, 11, 8),
        2: DateTime(2026, 11, 11, 8),
        3: DateTime(2026, 11, 11, 8),
        4: DateTime(2026, 11, 10, 21, 59),
      });
    });

    test('keep the moved notification on the next morning', () {
      final moments = guarded([
        card(1, DateTime(2026, 11, 10, 23, 10)),
      ], DateTime(2026, 11, 11, 7));
      expect(moments[1], DateTime(2026, 11, 11, 8));
    });

    test('hold a late notification until their end', () {
      final noon = DateTime(2026, 11, 10, 12);
      final moments = guarded([
        card(1, noon),
        card(2, noon, notifiedAt: noon),
      ], DateTime(2026, 11, 10, 23));
      expect(moments, {1: DateTime(2026, 11, 11, 8), 2: noon});
      // Outside them, a late notification is shown at once.
      expect(guarded([card(1, noon)], DateTime(2026, 11, 10, 18)), {
        1: DateTime(2026, 11, 10, 18),
      });
    });

    test('are off by default', () {
      final moments = planner.plan(
        [card(1, DateTime(2026, 11, 10, 23, 10))],
        now: DateTime(2026, 11, 10, 21),
        timeSettings: fixed,
        guards: NotificationGuards.defaults,
      );
      expect(moments[1], DateTime(2026, 11, 10, 23, 10));
    });

    test('overlap a span of the day', () {
      const morning = ClockTime(7, 0);
      const noon = ClockTime(12, 0);
      // 22:00 to 08:00: a span ending in them, starting in them, or holding
      // their start overlaps; a span between 08:00 and 22:00 does not.
      expect(guards.overlapsQuiet(morning, noon), isTrue);
      expect(guards.overlapsQuiet(noon, const ClockTime(23, 0)), isTrue);
      expect(guards.overlapsQuiet(noon, const ClockTime(21, 59)), isFalse);
      expect(
        guards.overlapsQuiet(const ClockTime(8, 0), const ClockTime(22, 0)),
        isTrue,
      );
      expect(
        guards.overlapsQuiet(const ClockTime(8, 0), const ClockTime(21, 59)),
        isFalse,
      );
      // Within a day: a span holding the whole quiet interval overlaps.
      final nap = guards.copyWith(
        quietStart: const ClockTime(13, 0),
        quietEnd: const ClockTime(14, 0),
      );
      expect(
        nap.overlapsQuiet(const ClockTime(9, 0), const ClockTime(18, 0)),
        isTrue,
      );
      expect(
        nap.overlapsQuiet(const ClockTime(9, 0), const ClockTime(12, 59)),
        isFalse,
      );
      expect(
        guards.copyWith(quietHoursEnabled: false).overlapsQuiet(morning, noon),
        isFalse,
      );
    });

    test('may stay within a day', () {
      final nap = guards.copyWith(
        quietStart: const ClockTime(13, 0),
        quietEnd: const ClockTime(14, 30),
      );
      expect(nap.isQuiet(const ClockTime(13, 45)), isTrue);
      expect(nap.isQuiet(const ClockTime(14, 30)), isFalse);
      expect(nap.isQuiet(const ClockTime(23, 0)), isFalse);
    });
  });

  test('a card still due after its moment comes back the next day', () {
    final retry = planner.nextDayRetry(
      now: DateTime(2026, 11, 10, 18),
      timeSettings: fixed,
      guards: NotificationGuards.defaults.copyWith(
        quietHoursEnabled: true,
        quietStart: const ClockTime(22, 0),
        quietEnd: const ClockTime(13, 0),
      ),
    );
    expect(retry, DateTime(2026, 11, 11, 13));
  });

  group('a swipe reminder', () {
    final noon = DateTime(2026, 11, 10, 12);

    test('notifies a swiped card again at its moment, outside any range', () {
      // Both due at the start of the range: only the card not swiped is
      // spread over it.
      final rangeStart = DateTime(2026, 11, 10, 9);
      final moments = plan([
        card(
          1,
          rangeStart,
          notifiedAt: rangeStart,
          remindAt: DateTime(2026, 11, 10, 14),
        ),
        card(2, rangeStart, notifiedAt: rangeStart),
      ], now: DateTime(2026, 11, 10, 10));
      expect(moments, {1: DateTime(2026, 11, 10, 14), 2: rangeStart});
    });

    test('is over once the card is notified again', () {
      final reminded = DateTime(2026, 11, 10, 14);
      final moments = plan(
        [card(1, noon, notifiedAt: reminded, remindAt: reminded)],
        now: DateTime(2026, 11, 10, 15),
        timeSettings: fixed,
      );
      expect(moments, {1: noon});
    });

    test('of an earlier day gives way to the daily slot', () {
      final yesterday = DateTime(2026, 11, 9, 12);
      final moments = plan(
        [
          card(
            1,
            yesterday,
            notifiedAt: yesterday,
            remindAt: DateTime(2026, 11, 9, 14),
          ),
        ],
        now: DateTime(2026, 11, 10, 8),
        timeSettings: fixed,
      );
      expect(moments, {1: noon});
    });

    test('comes the delay after the swipe', () {
      expect(
        planner.swipeReminderAt(
          DateTime(2026, 11, 10, 12, 30),
          delay: const Duration(hours: 2),
        ),
        DateTime(2026, 11, 10, 14, 30),
      );
    });

    test('is dropped after the end of the day', () {
      expect(
        planner.swipeReminderAt(
          DateTime(2026, 11, 11, 3, 30),
          delay: const Duration(hours: 1),
        ),
        isNull,
      );
    });

    test('is dropped in the quiet hours', () {
      final guards = NotificationGuards.defaults.copyWith(
        quietHoursEnabled: true,
      );
      expect(
        planner.swipeReminderAt(
          DateTime(2026, 11, 10, 21, 30),
          delay: const Duration(hours: 1),
          guards: guards,
        ),
        isNull,
      );
      expect(
        planner.swipeReminderAt(
          DateTime(2026, 11, 10, 20, 30),
          delay: const Duration(hours: 1),
          guards: guards,
        ),
        DateTime(2026, 11, 10, 21, 30),
      );
    });
  });
}
