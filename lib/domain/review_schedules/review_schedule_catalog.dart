import '../groups/sequence_end.dart';
import 'review_schedule.dart';

/// Snapshot of every review schedule, of the review schedule of each group and of the end of
/// sequence of each group, to resolve the rhythm of many groups at once
/// (lists, sessions) without querying.
class ReviewScheduleCatalog {
  const ReviewScheduleCatalog({
    required this.reviewSchedulesById,
    required this.globalReviewScheduleId,
    required this.groupReviewScheduleIds,
    required this.groupSequenceEnds,
  });

  final Map<int, ReviewSchedule> reviewSchedulesById;

  /// The review schedule given to a new group, and to the groups of a deleted review schedule.
  /// A group that already has a review schedule does not follow its changes.
  final int globalReviewScheduleId;

  /// Review schedule followed by each group.
  final Map<int, int> groupReviewScheduleIds;

  /// End of sequence chosen by each group.
  final Map<int, SequenceEnd> groupSequenceEnds;

  ReviewSchedule get globalReviewSchedule =>
      reviewSchedulesById[globalReviewScheduleId]!;

  /// Number of groups that follow [reviewScheduleId].
  int groupCountFollowing(int reviewScheduleId) => groupReviewScheduleIds.values
      .where((followed) => followed == reviewScheduleId)
      .length;

  /// Review schedule followed by the cards of [groupId]; the global review schedule for a group
  /// created after the snapshot.
  ReviewSchedule reviewScheduleForGroup(int groupId) =>
      reviewSchedulesById[groupReviewScheduleIds[groupId] ??
          globalReviewScheduleId]!;

  /// End of sequence of the cards of [groupId].
  SequenceEnd sequenceEndForGroup(int groupId) =>
      groupSequenceEnds[groupId] ?? SequenceEnd.standard;
}
