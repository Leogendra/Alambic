import 'package:drift/drift.dart';

import '../../../domain/review_schedules/built_in_review_schedule_key.dart';
import '../../../domain/review_schedules/failure_behavior.dart';
import '../../../domain/review_schedules/review_schedule.dart';
import '../converters/review_schedule_interval_list_converter.dart';

@UseRowClass(ReviewSchedule)
class ReviewSchedules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get builtInKey =>
      textEnum<BuiltInReviewScheduleKey>().nullable()();
  TextColumn get intervals =>
      text().map(const ReviewScheduleIntervalListConverter())();
  TextColumn get failureBehavior => textEnum<FailureBehavior>()();
}
