import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/groups/remanence_interval.dart';
import 'package:alambic/domain/groups/sequence_end.dart';
import 'package:alambic/domain/review_schedules/review_schedule_catalog.dart';

import '../test_groups.dart';
import '../test_review_schedules.dart';

void main() {
  final catalog = ReviewScheduleCatalog(
    reviewSchedulesById: {
      standardReviewSchedule.id: standardReviewSchedule,
      intensiveReviewSchedule.id: intensiveReviewSchedule,
    },
    globalReviewScheduleId: standardReviewSchedule.id,
    groupReviewScheduleIds: {
      10: intensiveReviewSchedule.id,
      11: standardReviewSchedule.id,
    },
    groupSequenceEnds: {
      10: acquiredEnd,
      11: remanence(RemanenceInterval.oneYear),
    },
  );

  test('a group follows its own review schedule', () {
    expect(catalog.reviewScheduleForGroup(10), intensiveReviewSchedule);
    expect(catalog.reviewScheduleForGroup(11), standardReviewSchedule);
  });

  test(
    'a group created after the snapshot follows the global review schedule',
    () {
      expect(catalog.reviewScheduleForGroup(12), standardReviewSchedule);
    },
  );

  test('each group has its own end of sequence', () {
    expect(catalog.sequenceEndForGroup(10), acquiredEnd);
    expect(
      catalog.sequenceEndForGroup(11),
      remanence(RemanenceInterval.oneYear),
    );
    expect(catalog.sequenceEndForGroup(12), SequenceEnd.standard);
  });

  test('counts the groups that follow a review schedule', () {
    expect(catalog.groupCountFollowing(intensiveReviewSchedule.id), 1);
    expect(catalog.groupCountFollowing(standardReviewSchedule.id), 1);
  });
}
