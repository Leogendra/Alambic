import '../scheduling/clock_time.dart';
import 'notification_mode.dart';
import 'notification_time_kind.dart';

/// When and how the reviews are notified, set once for the whole app in
/// Settings: no group or review schedule has its own notification time or mode.
class NotificationTimeSettings {
  const NotificationTimeSettings({
    required this.scheduleKind,
    required this.fixedTime,
    required this.rangeStart,
    required this.rangeEnd,
    required this.notificationMode,
    required this.mixGroups,
  });

  static const NotificationTimeSettings defaults = NotificationTimeSettings(
    scheduleKind: NotificationTimeKind.fixedTime,
    fixedTime: ClockTime(12, 0),
    rangeStart: ClockTime(9, 0),
    rangeEnd: ClockTime(18, 0),
    notificationMode: NotificationMode.perCard,
    mixGroups: false,
  );

  final NotificationTimeKind scheduleKind;
  final ClockTime fixedTime;
  final ClockTime rangeStart;
  final ClockTime rangeEnd;
  final NotificationMode notificationMode;

  /// The cards of every group come in one random order. Otherwise they come
  /// group by group, the groups and the cards of each group in a random
  /// order, and each group has its own grouped notification.
  final bool mixGroups;

  /// Time at which day-based reviews become due.
  ///
  /// With a range, dues are anchored at its start; spreading the notifications
  /// over the range is the job of the notification planning.
  ClockTime get dailySlot => switch (scheduleKind) {
    NotificationTimeKind.fixedTime => fixedTime,
    NotificationTimeKind.timeRange => rangeStart,
  };

  /// The end of the time range never precedes its start: a range does not
  /// run past midnight.
  bool get hasOrderedRange => rangeEnd.compareTo(rangeStart) >= 0;

  /// One notification per card spread over a time range; a grouped notification
  /// stays at the start of the range.
  bool get spreadsOverRange =>
      scheduleKind == NotificationTimeKind.timeRange &&
      notificationMode == NotificationMode.perCard;

  NotificationTimeSettings copyWith({
    NotificationTimeKind? scheduleKind,
    ClockTime? fixedTime,
    ClockTime? rangeStart,
    ClockTime? rangeEnd,
    NotificationMode? notificationMode,
    bool? mixGroups,
  }) => NotificationTimeSettings(
    scheduleKind: scheduleKind ?? this.scheduleKind,
    fixedTime: fixedTime ?? this.fixedTime,
    rangeStart: rangeStart ?? this.rangeStart,
    rangeEnd: rangeEnd ?? this.rangeEnd,
    notificationMode: notificationMode ?? this.notificationMode,
    mixGroups: mixGroups ?? this.mixGroups,
  );

  @override
  bool operator ==(Object other) =>
      other is NotificationTimeSettings &&
      other.scheduleKind == scheduleKind &&
      other.fixedTime == fixedTime &&
      other.rangeStart == rangeStart &&
      other.rangeEnd == rangeEnd &&
      other.notificationMode == notificationMode &&
      other.mixGroups == mixGroups;

  @override
  int get hashCode => Object.hash(
    scheduleKind,
    fixedTime,
    rangeStart,
    rangeEnd,
    notificationMode,
    mixGroups,
  );
}
