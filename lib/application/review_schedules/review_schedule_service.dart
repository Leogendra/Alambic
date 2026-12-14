import '../../data/repositories/group_repository.dart';
import '../../data/repositories/review_schedule_repository.dart';
import '../../domain/review_schedules/built_in_review_schedules.dart';
import '../../domain/review_schedules/review_schedule.dart';
import '../scheduling/ignored_schedule_changes.dart';
import '../scheduling/schedule_change_listener.dart';

/// Creation, edition, duplication and deletion of review schedules.
class ReviewScheduleService {
  const ReviewScheduleService(
    this._reviewSchedules,
    this._groups, [
    this._scheduleChangeListener = const IgnoredScheduleChanges(),
  ]);

  final ReviewScheduleRepository _reviewSchedules;
  final GroupRepository _groups;

  /// Told when a review schedule is edited: its steps decide when its cards come
  /// back.
  final ScheduleChangeListener _scheduleChangeListener;

  /// A new review schedule starts from the Standard values.
  ReviewSchedule newDraft(String name) => BuiltInReviewSchedules.standard
      .copyWith(name: name, builtInKey: () => null);

  /// Stores [reviewSchedule]: inserted when it has no id yet, updated otherwise.
  /// Returns its id.
  Future<int> save(ReviewSchedule reviewSchedule) async {
    _checkValid(reviewSchedule);
    if (reviewSchedule.id == 0) {
      return _reviewSchedules.insert(reviewSchedule);
    } else {
      await _reviewSchedules.update(reviewSchedule);
      await _scheduleChangeListener.onSchedulesChanged();
      return reviewSchedule.id;
    }
  }

  /// The global review schedule is the one given to the groups created from now on and
  /// to those of a deleted review schedule. Existing groups keep their own review schedule, so
  /// no card is touched.
  Future<void> setGlobalReviewSchedule(int reviewScheduleId) =>
      _reviewSchedules.setGlobalReviewScheduleId(reviewScheduleId);

  /// Stores a copy of [reviewSchedule] under [copyName] and returns its id. The copy is
  /// never a shipped review schedule, even when copied from one.
  Future<int> duplicate(ReviewSchedule reviewSchedule, String copyName) =>
      _reviewSchedules.insert(
        reviewSchedule.copyWith(id: 0, name: copyName, builtInKey: () => null),
      );

  /// Deletes a review schedule other than the global one. The groups that follow it
  /// move to the global review schedule, keeping the steps and due dates of their
  /// cards; their notifications follow it.
  Future<void> delete(int reviewScheduleId) async {
    await _reviewSchedules.transaction(() async {
      final catalog = await _reviewSchedules.loadCatalog();
      if (reviewScheduleId == catalog.globalReviewScheduleId) {
        throw StateError('The global review schedule cannot be deleted.');
      }
      await _groups.moveReviewSchedule(
        reviewScheduleId,
        catalog.globalReviewScheduleId,
      );
      await _reviewSchedules.delete(reviewScheduleId);
    });
    await _scheduleChangeListener.onSchedulesChanged();
  }

  void _checkValid(ReviewSchedule reviewSchedule) {
    if (reviewSchedule.name.trim().isEmpty) {
      throw ArgumentError.value(
        reviewSchedule.name,
        'name',
        'must not be empty',
      );
    } else if (reviewSchedule.intervals.isEmpty) {
      throw ArgumentError.value(
        reviewSchedule.intervals,
        'intervals',
        'needs a step',
      );
    }
  }
}
