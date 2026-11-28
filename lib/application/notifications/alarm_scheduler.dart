/// Wakes the app up at a given moment, even when it is closed. Implemented
/// per platform; the wake-up shows whatever is due at that moment. Wake-ups
/// are inexact: the system may deliver one a few minutes late.
abstract interface class AlarmScheduler {
  /// Schedules the wake-up [id] at [at], replacing any wake-up with that id.
  /// It survives a restart of the phone.
  Future<void> schedule(int id, DateTime at);

  Future<void> cancel(int id);
}
