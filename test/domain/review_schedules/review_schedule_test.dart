import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/review_schedules/failure_behavior.dart';
import 'package:alambic/domain/review_schedules/interval_unit.dart';
import 'package:alambic/domain/review_schedules/review_schedule.dart';
import 'package:alambic/domain/review_schedules/review_schedule_interval.dart';

void main() {
  const tenMinutes = ReviewScheduleInterval(10, IntervalUnit.minute);
  const oneDay = ReviewScheduleInterval(1, IntervalUnit.day);
  const threeDays = ReviewScheduleInterval(3, IntervalUnit.day);
  const oneWeek = ReviewScheduleInterval(1, IntervalUnit.week);
  const oneMonth = ReviewScheduleInterval(1, IntervalUnit.month);

  ReviewSchedule reviewScheduleOf(List<ReviewScheduleInterval> intervals) =>
      ReviewSchedule(
        id: 1,
        name: 'Test',
        builtInKey: null,
        intervals: intervals,
        failureBehavior: FailureBehavior.stepBack,
      );

  group('withStep', () {
    test('puts the new step between its nearest and furthest neighbours', () {
      final reviewSchedule = reviewScheduleOf([oneDay, oneWeek, oneMonth])
          .withStep(threeDays);
      expect(reviewSchedule.intervals, [oneDay, threeDays, oneWeek, oneMonth]);
    });

    test('puts a step shorter than all the others first', () {
      final reviewSchedule = reviewScheduleOf([oneDay, oneWeek])
          .withStep(tenMinutes);
      expect(reviewSchedule.intervals, [tenMinutes, oneDay, oneWeek]);
    });

    test('puts a step longer than all the others last', () {
      final reviewSchedule = reviewScheduleOf([tenMinutes, oneDay])
          .withStep(oneMonth);
      expect(reviewSchedule.intervals, [tenMinutes, oneDay, oneMonth]);
    });

    test('ranks steps by length whatever their unit', () {
      const nineDays = ReviewScheduleInterval(9, IntervalUnit.day);
      const twoHours = ReviewScheduleInterval(2, IntervalUnit.hour);
      final reviewSchedule = reviewScheduleOf([oneWeek])
          .withStep(nineDays)
          .withStep(twoHours);
      expect(reviewSchedule.intervals, [twoHours, oneWeek, nineDays]);
    });

    test('does not change the review schedule it is called on', () {
      final reviewSchedule = reviewScheduleOf([oneDay, oneMonth]);
      reviewSchedule.withStep(oneWeek);
      expect(reviewSchedule.intervals, [oneDay, oneMonth]);
    });
  });

  group('normalized', () {
    ReviewScheduleInterval normalized(int amount, IntervalUnit unit) =>
        ReviewScheduleInterval(amount, unit).normalized;

    test('converts exact multiples to the next unit', () {
      expect(
        normalized(60, IntervalUnit.minute),
        const ReviewScheduleInterval(1, IntervalUnit.hour),
      );
      expect(normalized(24, IntervalUnit.hour), oneDay);
      expect(normalized(7, IntervalUnit.day), oneWeek);
      expect(normalized(4, IntervalUnit.week), oneMonth);
      expect(normalized(30, IntervalUnit.day), oneMonth);
      expect(
        normalized(12, IntervalUnit.month),
        const ReviewScheduleInterval(1, IntervalUnit.year),
      );
    });

    test('chains conversions', () {
      expect(normalized(168, IntervalUnit.hour), oneWeek);
      expect(normalized(28, IntervalUnit.day), oneMonth);
      expect(
        normalized(365, IntervalUnit.day),
        const ReviewScheduleInterval(1, IntervalUnit.year),
      );
      expect(
        normalized(48, IntervalUnit.hour),
        const ReviewScheduleInterval(2, IntervalUnit.day),
      );
    });

    test('keeps an interval no unit holds exactly', () {
      expect(
        normalized(5, IntervalUnit.week),
        const ReviewScheduleInterval(5, IntervalUnit.week),
      );
      expect(
        normalized(10, IntervalUnit.day),
        const ReviewScheduleInterval(10, IntervalUnit.day),
      );
      expect(
        normalized(18, IntervalUnit.month),
        const ReviewScheduleInterval(18, IntervalUnit.month),
      );
    });
  });

  group('withoutStep', () {
    test('removes the step at the index', () {
      final reviewSchedule = reviewScheduleOf([oneDay, oneWeek, oneMonth])
          .withoutStep(1);
      expect(reviewSchedule.intervals, [oneDay, oneMonth]);
    });

    test('puts back in order a sequence that was not', () {
      final reviewSchedule = reviewScheduleOf([oneMonth, oneDay, oneWeek])
          .withoutStep(2);
      expect(reviewSchedule.intervals, [oneDay, oneMonth]);
    });
  });
}
