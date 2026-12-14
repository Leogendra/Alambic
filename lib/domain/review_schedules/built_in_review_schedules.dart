import 'built_in_review_schedule_key.dart';
import 'failure_behavior.dart';
import 'interval_unit.dart';
import 'review_schedule.dart';
import 'review_schedule_interval.dart';

/// Review schedules created on first launch. Their [ReviewSchedule.id] is 0 until stored.
abstract final class BuiltInReviewSchedules {
  static const ReviewSchedule standard = ReviewSchedule(
    id: 0,
    name: 'Standard',
    builtInKey: BuiltInReviewScheduleKey.standard,
    intervals: [
      ReviewScheduleInterval(1, IntervalUnit.day),
      ReviewScheduleInterval(2, IntervalUnit.day),
      ReviewScheduleInterval(1, IntervalUnit.week),
      ReviewScheduleInterval(1, IntervalUnit.month),
      ReviewScheduleInterval(3, IntervalUnit.month),
      ReviewScheduleInterval(6, IntervalUnit.month),
    ],
    failureBehavior: FailureBehavior.stepBack,
  );

  static const ReviewSchedule intensive = ReviewSchedule(
    id: 0,
    name: 'Intensive',
    builtInKey: BuiltInReviewScheduleKey.intensive,
    intervals: [
      ReviewScheduleInterval(1, IntervalUnit.hour),
      ReviewScheduleInterval(3, IntervalUnit.hour),
      ReviewScheduleInterval(1, IntervalUnit.day),
      ReviewScheduleInterval(3, IntervalUnit.day),
      ReviewScheduleInterval(1, IntervalUnit.week),
    ],
    failureBehavior: FailureBehavior.stepBack,
  );

  static const List<ReviewSchedule> all = [standard, intensive];

  static ReviewSchedule of(BuiltInReviewScheduleKey key) => switch (key) {
    BuiltInReviewScheduleKey.standard => standard,
    BuiltInReviewScheduleKey.intensive => intensive,
  };
}
