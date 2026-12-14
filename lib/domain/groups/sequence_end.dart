import '../review_schedules/review_schedule.dart';
import '../review_schedules/review_schedule_interval.dart';
import 'after_last_step.dart';
import 'remanence_interval.dart';

/// How a group ends the sequence of its review schedule. It belongs to the group, not
/// to the review schedule, so that two groups can share a rhythm and end it
/// differently.
class SequenceEnd {
  const SequenceEnd({
    required this.afterLastStep,
    required this.remanenceInterval,
  });

  /// Learned after the last step: the end of a new group. Its remanence
  /// interval, 6 months, is the one offered when remanence is chosen.
  static const SequenceEnd standard = SequenceEnd(
    afterLastStep: AfterLastStep.acquired,
    remanenceInterval: RemanenceInterval.sixMonths,
  );

  final AfterLastStep afterLastStep;
  final RemanenceInterval remanenceInterval;

  /// Interval waited in remanence after the sequence of [reviewSchedule]: the
  /// interval of the group, or the last step when it is longer, so that a
  /// short review schedule does not come back more often in remanence than in its
  /// sequence.
  ReviewScheduleInterval remanenceAfter(ReviewSchedule reviewSchedule) {
    final groupInterval = remanenceInterval.interval;
    final lastStep = reviewSchedule.intervals.last;
    return lastStep.length > groupInterval.length ? lastStep : groupInterval;
  }

  @override
  bool operator ==(Object other) =>
      other is SequenceEnd &&
      other.afterLastStep == afterLastStep &&
      other.remanenceInterval == remanenceInterval;

  @override
  int get hashCode => Object.hash(afterLastStep, remanenceInterval);
}
