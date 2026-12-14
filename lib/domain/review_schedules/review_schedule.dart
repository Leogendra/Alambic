import 'dart:math';

import 'built_in_review_schedule_key.dart';
import 'failure_behavior.dart';
import 'review_schedule_interval.dart';

/// The rhythm of the reviews: a fixed sequence of intervals walked step by
/// step. A group picks a whole review schedule or inherits the global one: there is no
/// field-by-field override. What happens after the last step is set by the
/// group, not by the review schedule.
class ReviewSchedule {
  const ReviewSchedule({
    required this.id,
    required this.name,
    required this.builtInKey,
    required this.intervals,
    required this.failureBehavior,
  });

  final int id;
  final String name;
  final BuiltInReviewScheduleKey? builtInKey;
  final List<ReviewScheduleInterval> intervals;
  final FailureBehavior failureBehavior;

  /// Number of steps of the sequence; the last valid step index is `length - 1`.
  int get sequenceLength => intervals.length;

  int get lastStep => sequenceLength - 1;

  /// A step kept from a longer sequence is brought back to the last step.
  int? clampStep(int? step) => step == null ? null : min(step, lastStep);

  /// The review schedule with [step] added, its sequence ordered from the nearest step
  /// to the furthest.
  ReviewSchedule withStep(ReviewScheduleInterval step) =>
      copyWith(intervals: _nearestFirst([...intervals, step]));

  /// The review schedule without the step at [index], its sequence ordered from the
  /// nearest step to the furthest.
  ReviewSchedule withoutStep(int index) =>
      copyWith(intervals: _nearestFirst([...intervals]..removeAt(index)));

  static List<ReviewScheduleInterval> _nearestFirst(
    List<ReviewScheduleInterval> steps,
  ) => steps..sort((first, second) => first.length.compareTo(second.length));

  ReviewSchedule copyWith({
    int? id,
    String? name,
    BuiltInReviewScheduleKey? Function()? builtInKey,
    List<ReviewScheduleInterval>? intervals,
    FailureBehavior? failureBehavior,
  }) => ReviewSchedule(
    id: id ?? this.id,
    name: name ?? this.name,
    builtInKey: builtInKey != null ? builtInKey() : this.builtInKey,
    intervals: intervals ?? this.intervals,
    failureBehavior: failureBehavior ?? this.failureBehavior,
  );
}
