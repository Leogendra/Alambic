import '../../domain/notifications/notification_mode.dart';
import '../../domain/notifications/reminder_settings.dart';
import '../../domain/notifications/schedule_kind.dart';
import '../../l10n/generated/app_localizations.dart';

/// Short descriptions of the schedule, the mode and the swipe reminder of the
/// notifications, as in "12:00", "Grouped reminder" or "1 h".
extension ReminderSettingsLabels on AppLocalizations {
  String scheduleLabel(ReminderSettings reminders) =>
      switch (reminders.scheduleKind) {
        ScheduleKind.fixedTime => reminders.fixedTime.toString(),
        ScheduleKind.timeRange => scheduleRangeValue(
          reminders.rangeStart.toString(),
          reminders.rangeEnd.toString(),
        ),
      };

  String notificationModeLabel(ReminderSettings reminders) =>
      switch (reminders.notificationMode) {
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
