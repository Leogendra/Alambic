import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../domain/notifications/notification_guards.dart';
import '../../domain/notifications/notification_time_settings.dart';
import '../../domain/scheduling/daily_slot_move.dart';
import '../clock.dart';
import '../scheduling/scheduling_providers.dart';
import 'notification_settings_service.dart';

/// The schedule and mode of the notifications set in Settings.
final notificationTimeSettingsProvider =
    StreamProvider<NotificationTimeSettings>(
      (ref) => ref
          .watch(notificationSettingsRepositoryProvider)
          .watchNotificationTimeSettings(),
    );

/// The notification safeguards set in Settings.
final notificationGuardsProvider = StreamProvider<NotificationGuards>(
  (ref) => ref.watch(notificationSettingsRepositoryProvider).watchGuards(),
);

/// Delay after which a swiped notification comes back, `null` when off.
final swipeReminderDelayProvider = StreamProvider<Duration?>(
  (ref) => ref
      .watch(notificationSettingsRepositoryProvider)
      .watchSwipeReminderDelay(),
);

final notificationSettingsServiceProvider = Provider(
  (ref) => NotificationSettingsService(
    settings: ref.watch(notificationSettingsRepositoryProvider),
    cards: ref.watch(cardRepositoryProvider),
    slotMove: DailySlotMove(ref.watch(schedulingCalendarProvider)),
    clock: ref.watch(clockProvider),
    scheduleChangeListener: ref.watch(scheduleChangeListenerProvider),
  ),
);
