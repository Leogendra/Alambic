import 'package:drift/drift.dart';

import '../../domain/notifications/notification_guards.dart';
import '../../domain/notifications/notification_time_settings.dart';
import '../database/alambic_database.dart';

/// The notification time and mode of the notifications, and the safeguards.
class NotificationSettingsRepository {
  const NotificationSettingsRepository(this._database);

  final AlambicDatabase _database;

  Stream<NotificationTimeSettings> watchNotificationTimeSettings() =>
      _settings().watchSingle().map(_notificationTimeSettings);

  /// A plain read rather than the first value of a stream: it may run inside
  /// a transaction while a screen watches the same query.
  Future<NotificationTimeSettings> loadNotificationTimeSettings() =>
      _settings().getSingle().then(_notificationTimeSettings);

  Future<void> saveNotificationTimeSettings(
    NotificationTimeSettings timeSettings,
  ) => _database
      .update(_database.appSettings)
      .write(
        AppSettingsCompanion(
          scheduleKind: Value(timeSettings.scheduleKind),
          fixedTime: Value(timeSettings.fixedTime),
          rangeStart: Value(timeSettings.rangeStart),
          rangeEnd: Value(timeSettings.rangeEnd),
          notificationMode: Value(timeSettings.notificationMode),
          mixGroups: Value(timeSettings.mixGroups),
        ),
      );

  Stream<NotificationGuards> watchGuards() =>
      _settings().watchSingle().map(_guards);

  /// A plain read, like [loadNotificationTimeSettings]: an answer reads it inside a
  /// transaction.
  Future<NotificationGuards> loadGuards() =>
      _settings().getSingle().then(_guards);

  Future<void> saveGuards(NotificationGuards guards) => _database
      .update(_database.appSettings)
      .write(
        AppSettingsCompanion(
          smoothDueDates: Value(guards.smoothDueDates),
          quietHoursEnabled: Value(guards.quietHoursEnabled),
          quietStart: Value(guards.quietStart),
          quietEnd: Value(guards.quietEnd),
          autoGroupEnabled: Value(guards.autoGroupEnabled),
          autoGroupThreshold: Value(guards.autoGroupThreshold),
        ),
      );

  /// Delay after which a swiped notification comes back; `null` when a
  /// swipe leaves it to the next day.
  Stream<Duration?> watchSwipeReminderDelay() =>
      _settings().watchSingle().map(_swipeReminderDelay);

  /// A plain read, like [loadNotificationTimeSettings].
  Future<Duration?> loadSwipeReminderDelay() =>
      _settings().getSingle().then(_swipeReminderDelay);

  Future<void> saveSwipeReminderDelay(Duration? delay) => _database
      .update(_database.appSettings)
      .write(
        AppSettingsCompanion(swipeReminderMinutes: Value(delay?.inMinutes)),
      );

  static Duration? _swipeReminderDelay(AppSettingsRow settings) =>
      switch (settings.swipeReminderMinutes) {
        final minutes? => Duration(minutes: minutes),
        null => null,
      };

  static NotificationGuards _guards(AppSettingsRow settings) =>
      NotificationGuards(
        smoothDueDates: settings.smoothDueDates,
        quietHoursEnabled: settings.quietHoursEnabled,
        quietStart: settings.quietStart,
        quietEnd: settings.quietEnd,
        autoGroupEnabled: settings.autoGroupEnabled,
        autoGroupThreshold: settings.autoGroupThreshold,
      );

  static NotificationTimeSettings _notificationTimeSettings(
    AppSettingsRow settings,
  ) => NotificationTimeSettings(
    scheduleKind: settings.scheduleKind,
    fixedTime: settings.fixedTime,
    rangeStart: settings.rangeStart,
    rangeEnd: settings.rangeEnd,
    notificationMode: settings.notificationMode,
    mixGroups: settings.mixGroups,
  );

  SimpleSelectStatement<$AppSettingsTable, AppSettingsRow> _settings() =>
      _database.select(_database.appSettings);
}
