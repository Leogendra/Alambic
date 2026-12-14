import 'dart:math';

import '../../data/repositories/card_repository.dart';
import '../../data/repositories/group_repository.dart';
import '../../data/repositories/notification_settings_repository.dart';
import '../../data/repositories/pause_repository.dart';
import '../../domain/cards/asked_side_draw.dart';
import '../../domain/cards/flashcard.dart';
import '../../domain/groups/card_group.dart';
import '../../domain/notifications/delivery_planner.dart';
import '../../domain/notifications/notification_mode.dart';
import '../../domain/notifications/notification_order.dart';
import '../../domain/notifications/notification_timing.dart';
import '../clock.dart';
import '../distillation/distillation_service.dart';
import 'group_reminder_key.dart';
import 'grouped_reminders.dart';
import 'notification_planner.dart';
import 'notification_presenter.dart';
import 'review_notification_key.dart';
import 'review_prompt.dart';

/// Runs when the app wakes up: runs the daily pass of the distillations,
/// shows a notification for every card whose moment has come, in the
/// `NotificationOrder` of the day, then plans the next wake-ups. In the
/// grouped notification mode, a card is announced by the grouped notification
/// of its group, or of every group when they are mixed, instead. With one
/// notification per card, that grouped notification replaces the notifications
/// of its cards beyond the auto grouping threshold, counted per group or over
/// every group once they are mixed, and a card whose grouped notification is
/// on screen joins it.
/// The content is read from the database at that moment, never fixed when
/// the wake-up was planned, and the asked face is drawn for each
/// notification. Nothing is shown during the global pause.
class NotificationDispatcher {
  const NotificationDispatcher({
    required this._cards,
    required this._groups,
    required this._settings,
    required this._pauses,
    required this._distillations,
    required this._groupedReminders,
    required this._presenter,
    required this._planner,
    required this._deliveryPlanner,
    required this._clock,
    required this._random,
  });

  final CardRepository _cards;
  final GroupRepository _groups;
  final NotificationSettingsRepository _settings;
  final PauseRepository _pauses;
  final DistillationService _distillations;
  final GroupedReminders _groupedReminders;
  final NotificationPresenter _presenter;
  final NotificationPlanner _planner;
  final DeliveryPlanner _deliveryPlanner;
  final Clock _clock;
  final Random _random;

  /// Returns how many cards were notified, so that the app, when it runs the
  /// pass itself, can tell the user.
  Future<int> dispatchDue() async {
    await _distillations.advance();
    if (await _pauses.loadGlobalPause() != null) {
      await _planner.replan();
      return 0;
    }
    final now = _clock();
    final groups = {
      for (final group in await _groups.watchAll().first) group.id: group,
    };
    final cards = await _cards.getAll();
    final guards = await _settings.loadGuards();
    final notificationTimeSettings = await _settings
        .loadNotificationTimeSettings();
    final deliveries = _deliveryPlanner.plan(
      cards,
      now: now,
      timeSettings: notificationTimeSettings,
      guards: guards,
    );
    final notified = <Flashcard>[];
    for (final card in cards) {
      final deliverAt = deliveries[card.id];
      if (deliverAt != null &&
          NotificationTiming.shouldNotify(
            card,
            deliverAt: deliverAt,
            now: now,
            calendar: _deliveryPlanner.calendar,
          )) {
        notified.add(card);
        await _cards.markNotified(card.id, now);
      }
    }
    final ordered = NotificationOrder.sort(
      notified,
      day: _deliveryPlanner.calendar.dayOf(now),
      mixGroups: notificationTimeSettings.mixGroups,
    );
    // In the order of their first card, so that the groups come in the
    // order of the day.
    final byReminder = <GroupReminderKey, List<Flashcard>>{};
    for (final card in ordered) {
      byReminder
          .putIfAbsent(
            notificationTimeSettings.mixGroups
                ? const GroupReminderKey.all()
                : GroupReminderKey(card.groupId),
            () => [],
          )
          .add(card);
    }
    final grouped =
        notificationTimeSettings.notificationMode == NotificationMode.grouped;
    final shown = await _groupedReminders.shown();
    for (final MapEntry(:key, value: reminderCards) in byReminder.entries) {
      if (grouped ||
          shown.contains(key) ||
          guards.groupsAutomatically(reminderCards.length)) {
        await _groupedReminders.show(key, alert: true);
      } else {
        for (final card in reminderCards) {
          await _presenter.showPrompt(_prompt(card, groups));
        }
      }
    }
    await _planner.replan();
    return notified.length;
  }

  ReviewPrompt _prompt(Flashcard card, Map<int, CardGroup> groups) {
    final group = groups[card.groupId]!;
    return ReviewPrompt.of(
      key: ReviewNotificationKey(cardId: card.id),
      card: card,
      askedSide: AskedSideDraw.draw(group, _random),
      group: group,
    );
  }
}
