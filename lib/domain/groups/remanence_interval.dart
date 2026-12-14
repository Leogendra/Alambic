import '../review_schedules/interval_unit.dart';
import '../review_schedules/review_schedule_interval.dart';

/// Interval at which a card in remanence comes back, chosen by its group.
enum RemanenceInterval {
  threeMonths(ReviewScheduleInterval(3, IntervalUnit.month)),
  sixMonths(ReviewScheduleInterval(6, IntervalUnit.month)),
  oneYear(ReviewScheduleInterval(1, IntervalUnit.year));

  const RemanenceInterval(this.interval);

  final ReviewScheduleInterval interval;
}
