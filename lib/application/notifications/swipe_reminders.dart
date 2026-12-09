import '../../data/repositories/card_repository.dart';
import '../../data/repositories/notification_settings_repository.dart';
import '../../domain/notifications/delivery_planner.dart';
import '../clock.dart';
import 'group_reminder_key.dart';
import 'grouped_reminders.dart';
import 'notification_planner.dart';
import 'review_notification_key.dart';

/// Brings back the cards of a notification swiped away, after the delay set
/// in Settings: a swipe puts them off to later the same day instead of
/// leaving them to the next one. Answering is the only way to settle a card,
/// so a swipe records nothing. Without a delay, or when the reminder would
/// fall after the end of the day or in the quiet hours, the cards come back
/// at the daily slot of the next day, as before.
class SwipeReminders {
  const SwipeReminders({
    required this._cards,
    required this._settings,
    required this._groupedReminders,
    required this._planner,
    required this._deliveryPlanner,
    required this._clock,
  });

  final CardRepository _cards;
  final NotificationSettingsRepository _settings;
  final GroupedReminders _groupedReminders;
  final NotificationPlanner _planner;
  final DeliveryPlanner _deliveryPlanner;
  final Clock _clock;

  /// A card notification swiped away, its answer shown or not: its card, or
  /// every card left in its reminder when it was chained.
  Future<void> cardSwiped(ReviewNotificationKey key) async {
    final chain = key.chain;
    await _remind(
      chain == null
          ? [key.cardId]
          : [
              for (final card in await _groupedReminders.cardsOf(chain))
                card.id,
            ],
    );
  }

  /// A grouped reminder swiped away: every card it announced.
  Future<void> reminderSwiped(GroupReminderKey key) async => _remind([
    for (final card in await _groupedReminders.cardsOf(key)) card.id,
  ]);

  Future<void> _remind(List<int> cardIds) async {
    final delay = await _settings.loadSwipeReminderDelay();
    if (delay == null || cardIds.isEmpty) {
      return;
    }
    final remindAt = _deliveryPlanner.swipeReminderAt(
      _clock(),
      delay: delay,
      guards: await _settings.loadGuards(),
    );
    if (remindAt != null) {
      await _cards.setRemindAt(cardIds, remindAt);
      await _planner.replan();
    }
  }
}
