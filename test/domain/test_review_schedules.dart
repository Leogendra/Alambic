import 'package:alambic/domain/review_schedules/built_in_review_schedules.dart';
import 'package:alambic/domain/review_schedules/failure_behavior.dart';
import 'package:alambic/domain/review_schedules/interval_unit.dart';
import 'package:alambic/domain/review_schedules/review_schedule.dart';
import 'package:alambic/domain/review_schedules/review_schedule_interval.dart';

/// Standard review schedule with an id, as stored.
final ReviewSchedule standardReviewSchedule = BuiltInReviewSchedules.standard
    .copyWith(id: 1);

final ReviewSchedule intensiveReviewSchedule = BuiltInReviewSchedules.intensive
    .copyWith(id: 2);

/// Short sequence "1 d, 2 d, 4 d" to reach the end quickly.
ReviewSchedule shortSequence({
  FailureBehavior failureBehavior = FailureBehavior.stepBack,
}) => standardReviewSchedule.copyWith(
  id: 3,
  intervals: const [
    ReviewScheduleInterval(1, IntervalUnit.day),
    ReviewScheduleInterval(2, IntervalUnit.day),
    ReviewScheduleInterval(4, IntervalUnit.day),
  ],
  failureBehavior: failureBehavior,
);
