import '../scheduling/clock_time.dart';

/// Limits set on the notifications of every group, in Settings.
class NotificationGuards {
  const NotificationGuards({
    required this.smoothDueDates,
    required this.quietHoursEnabled,
    required this.quietStart,
    required this.quietEnd,
    required this.autoGroupEnabled,
    required this.autoGroupThreshold,
  });

  static const NotificationGuards defaults = NotificationGuards(
    smoothDueDates: false,
    quietHoursEnabled: false,
    quietStart: ClockTime(22, 0),
    quietEnd: ClockTime(8, 0),
    autoGroupEnabled: true,
    autoGroupThreshold: 10,
  );

  /// Whether an answer giving an interval of 15 days or more may move the due
  /// day to a less busy day nearby, see `DueSmoothing`.
  final bool smoothDueDates;

  /// "Do not disturb": notifications falling between [quietStart] and
  /// [quietEnd] are moved to [quietEnd].
  final bool quietHoursEnabled;
  final ClockTime quietStart;
  final ClockTime quietEnd;

  /// More than [autoGroupThreshold] notifications at the same moment are
  /// replaced by a single one.
  final bool autoGroupEnabled;
  final int autoGroupThreshold;

  /// Whether [time] falls in the quiet hours, which may span midnight.
  bool isQuiet(ClockTime time) {
    if (!quietHoursEnabled || quietStart == quietEnd) {
      return false;
    } else if (quietStart.compareTo(quietEnd) < 0) {
      return time.compareTo(quietStart) >= 0 && time.compareTo(quietEnd) < 0;
    } else {
      return time.compareTo(quietStart) >= 0 || time.compareTo(quietEnd) < 0;
    }
  }

  /// Whether the span from [start] to [end], which does not run past
  /// midnight, has a moment in the quiet hours.
  bool overlapsQuiet(ClockTime start, ClockTime end) {
    if (!quietHoursEnabled || quietStart == quietEnd) {
      return false;
    }
    return isQuiet(start) ||
        (quietStart.compareTo(start) >= 0 && quietStart.compareTo(end) <= 0);
  }

  /// Whether [count] notifications at the same moment are replaced by one.
  bool groupsAutomatically(int count) =>
      autoGroupEnabled && count > autoGroupThreshold;

  NotificationGuards copyWith({
    bool? smoothDueDates,
    bool? quietHoursEnabled,
    ClockTime? quietStart,
    ClockTime? quietEnd,
    bool? autoGroupEnabled,
    int? autoGroupThreshold,
  }) => NotificationGuards(
    smoothDueDates: smoothDueDates ?? this.smoothDueDates,
    quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
    autoGroupEnabled: autoGroupEnabled ?? this.autoGroupEnabled,
    autoGroupThreshold: autoGroupThreshold ?? this.autoGroupThreshold,
  );
}
