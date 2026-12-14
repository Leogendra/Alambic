import '../../domain/notifications/notification_mode.dart';
import '../../domain/notifications/notification_time_kind.dart';
import '../../domain/notifications/notification_time_settings.dart';
import '../../l10n/generated/app_localizations.dart';

/// Short descriptions of the notification time, the mode and the swipe
/// reminder, as in "12:00", "Grouped notification" or "1 h".
extension NotificationTimeSettingsLabels on AppLocalizations {
  String notificationTimeLabel(NotificationTimeSettings timeSettings) =>
      switch (timeSettings.scheduleKind) {
        NotificationTimeKind.fixedTime => timeSettings.fixedTime.toString(),
        NotificationTimeKind.timeRange => notificationTimeRangeValue(
          timeSettings.rangeStart.toString(),
          timeSettings.rangeEnd.toString(),
        ),
      };

  String notificationModeLabel(NotificationTimeSettings timeSettings) =>
      switch (timeSettings.notificationMode) {
        NotificationMode.perCard => notificationModePerCard,
        NotificationMode.grouped => notificationModeGrouped,
      };

  /// The delay of the swipe reminder, "Off" when a swipe leaves the card to
  /// the next day.
  String swipeReminderLabel(Duration? delay) => switch (delay) {
    null => swipeReminderOff,
    Duration(inMinutes: final minutes) when minutes < 60 => intervalMinutes(
      minutes,
    ),
    Duration(:final inHours) => intervalHours(inHours),
  };
}
