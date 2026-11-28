import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';

import '../../application/notifications/alarm_scheduler.dart';
import 'background_entry_points.dart';

/// Wake-ups through Android's AlarmManager. Each alarm runs
/// [onReviewAlarm] in a background isolate, app closed or not, and is
/// restored by the plugin after a restart of the phone.
///
/// The alarms are inexact: exact ones need a permission that Google Play
/// restricts, and Android may deliver an inexact one a few minutes late.
class AndroidAlarmScheduler implements AlarmScheduler {
  const AndroidAlarmScheduler();

  @override
  Future<void> schedule(int id, DateTime at) => AndroidAlarmManager.oneShotAt(
    at,
    id,
    onReviewAlarm,
    wakeup: true,
    allowWhileIdle: true,
    rescheduleOnReboot: true,
  );

  @override
  Future<void> cancel(int id) => AndroidAlarmManager.cancel(id);
}
