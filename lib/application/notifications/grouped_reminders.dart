import 'dart:math';

import '../../data/repositories/card_repository.dart';
import '../../data/repositories/group_repository.dart';
import '../../data/repositories/notification_settings_repository.dart';
import '../../domain/cards/asked_side_draw.dart';
import '../../domain/cards/flashcard.dart';
import '../../domain/notifications/delivery_planner.dart';
import '../../domain/notifications/notification_order.dart';
import '../../domain/notifications/notification_time_settings.dart';
import '../clock.dart';
import 'group_reminder.dart';
import 'group_reminder_key.dart';
import 'notification_presenter.dart';
import 'review_notification_key.dart';
import 'review_prompt.dart';

/// The grouped notifications: a single notification for the due cards of a
/// group ("Capitals: 5 cards to review"), or of every group ("12 cards to
/// review"). It opens the app on its cards, or "Start here" chains them
/// inside the notification, each answer replacing the card with the next
/// one, in the `NotificationOrder` of the day.
///
/// Each group has its grouped notification, or a single one gathers every
/// group when they are mixed. In the grouped notification mode, they announce
/// every card; with one notification per card, they gather the cards beyond
/// the auto grouping threshold. A grouped notification takes over the
/// notifications of its cards.
class GroupedReminders {
  const GroupedReminders({
    required this._cards,
    required this._groups,
    required this._settings,
    required this._presenter,
    required this._deliveryPlanner,
    required this._clock,
    required this._random,
  });

  final CardRepository _cards;
  final GroupRepository _groups;
  final NotificationSettingsRepository _settings;
  final NotificationPresenter _presenter;
  final DeliveryPlanner _deliveryPlanner;
  final Clock _clock;
  final Random _random;

  /// Shows the grouped notification of [key] with its current count, or closes it when
  /// no card is left. [alert] is `false` when only the count is refreshed.
  Future<void> show(GroupReminderKey key, {required bool alert}) async {
    final waiting = await cardsOf(key);
    if (waiting.isEmpty) {
      await _presenter.dismissGroupReminder(key);
    } else {
      await _presenter.showGroupReminder(
        GroupReminder.of(
          key,
          [for (final card in waiting) card.groupId],
          await _groupNames(),
          alert: alert,
        ),
      );
      final waitingIds = {for (final card in waiting) card.id};
      for (final prompt in await _presenter.shownPrompts()) {
        if (prompt.chain == null && waitingIds.contains(prompt.cardId)) {
          await _presenter.dismiss(prompt);
        }
      }
    }
  }

  /// The grouped notifications on screen, shown as such or chaining their cards.
  Future<Set<GroupReminderKey>> shown() async => {
    ...(await _presenter.shownGroupReminders()).keys,
    for (final prompt in await _presenter.shownPrompts()) ?prompt.chain,
  };

  /// Updates, without alerting, the grouped notification of [key] showing [shownCount]
  /// cards when the count changed, or closes it when no card is left.
  Future<void> refresh(GroupReminderKey key, int shownCount) async {
    final count = (await cardsOf(key)).length;
    if (count != shownCount) {
      await show(key, alert: false);
    }
  }

  /// Asks the next card of [key] in the notification, drawing its asked
  /// face, or closes it when no card is left.
  Future<void> showNext(GroupReminderKey key) async {
    final waiting = await cardsOf(key);
    final group = waiting.isEmpty
        ? null
        : await _groups.find(waiting.first.groupId);
    if (group == null) {
      await _presenter.dismissGroupReminder(key);
    } else {
      final next = waiting.first;
      await _presenter.showPrompt(
        ReviewPrompt.of(
          key: ReviewNotificationKey(cardId: next.id, chain: key),
          card: next,
          askedSide: AskedSideDraw.draw(group, _random),
          group: group,
          chainRemaining: waiting.length,
        ),
      );
    }
  }

  /// Cards left in the grouped notification of [key], the card currently asked included.
  Future<int> remaining(GroupReminderKey key) async =>
      (await cardsOf(key)).length;

  /// Cards of the grouped notification whose moment has come, in the order
  /// of the day; none for a grouped notification the settings no longer
  /// offer.
  Future<List<Flashcard>> cardsOf(GroupReminderKey key) async {
    final notificationTimeSettings = await _settings
        .loadNotificationTimeSettings();
    if (!_offers(notificationTimeSettings, key)) {
      return const [];
    }
    final now = _clock();
    final groupId = key.groupId;
    final cards = groupId == null
        ? await _cards.getAll()
        : await _cards.getCardsOfGroup(groupId);
    final deliveries = _deliveryPlanner.plan(
      cards,
      now: now,
      timeSettings: notificationTimeSettings,
      guards: await _settings.loadGuards(),
    );
    return NotificationOrder.sort(
      [
        for (final card in cards)
          if (deliveries[card.id] case final deliverAt?
              when !deliverAt.isAfter(now))
            card,
      ],
      day: _deliveryPlanner.calendar.dayOf(now),
      mixGroups: notificationTimeSettings.mixGroups,
    );
  }

  /// A grouped notification per group while the groups are kept apart, one for every
  /// group once they are mixed.
  static bool _offers(
    NotificationTimeSettings settings,
    GroupReminderKey key,
  ) => key.isAll == settings.mixGroups;

  Future<Map<int, String>> _groupNames() async => {
    for (final group in await _groups.watchAll().first) group.id: group.name,
  };
}
