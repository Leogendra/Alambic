import 'package:drift/drift.dart';

import '../../domain/review_schedules/review_schedule.dart';
import 'alambic_database.dart';

/// Writes a domain [ReviewSchedule] into the review schedules table.
abstract final class ReviewScheduleCompanions {
  /// Companion for an insert: the stored id is assigned by the database.
  static PresetsCompanion forInsert(ReviewSchedule reviewSchedule) =>
      _fields(reviewSchedule).copyWith(id: const Value.absent());

  static PresetsCompanion forUpdate(ReviewSchedule reviewSchedule) =>
      _fields(reviewSchedule);

  static PresetsCompanion _fields(ReviewSchedule reviewSchedule) =>
      PresetsCompanion(
        id: Value(reviewSchedule.id),
        name: Value(reviewSchedule.name),
        builtInKey: Value(reviewSchedule.builtInKey),
        intervals: Value(reviewSchedule.intervals),
        failureBehavior: Value(reviewSchedule.failureBehavior),
      );
}
