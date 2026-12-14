import 'package:drift/drift.dart';

import '../../domain/review_schedules/review_schedule.dart';
import '../../domain/review_schedules/review_schedule_catalog.dart';
import '../database/review_schedule_companions.dart';
import '../database/alambic_database.dart';

/// Review schedules, the global review schedule, and the resolution snapshot built from them.
class ReviewScheduleRepository {
  const ReviewScheduleRepository(this._database);

  final AlambicDatabase _database;

  Future<T> transaction<T>(Future<T> Function() action) =>
      _database.transaction(action);

  Stream<List<ReviewSchedule>> watchAll() =>
      (_database.select(
            _database.reviewSchedules,
          )..orderBy([(reviewSchedule) => OrderingTerm.asc(reviewSchedule.id)]))
          .watch();

  Future<ReviewSchedule> getById(int id) => (_database.select(
    _database.reviewSchedules,
  )..where((reviewSchedule) => reviewSchedule.id.equals(id))).getSingle();

  /// Stores a new review schedule and returns its id.
  Future<int> insert(ReviewSchedule reviewSchedule) => _database
      .into(_database.reviewSchedules)
      .insert(ReviewScheduleCompanions.forInsert(reviewSchedule));

  Future<void> update(ReviewSchedule reviewSchedule) =>
      (_database.update(_database.reviewSchedules)
            ..where((row) => row.id.equals(reviewSchedule.id)))
          .write(ReviewScheduleCompanions.forUpdate(reviewSchedule));

  /// No group may still choose it: the foreign key refuses the deletion.
  Future<void> delete(int reviewScheduleId) =>
      (_database.delete(_database.reviewSchedules)..where(
            (reviewSchedule) => reviewSchedule.id.equals(reviewScheduleId),
          ))
          .go();

  Stream<int> watchGlobalReviewScheduleId() => _database
      .select(_database.appSettings)
      .watchSingle()
      .map((settings) => settings.globalReviewScheduleId);

  /// Changing the global review schedule keeps every step and due date as they are.
  Future<void> setGlobalReviewScheduleId(int reviewScheduleId) => _database
      .update(_database.appSettings)
      .write(
        AppSettingsCompanion(globalReviewScheduleId: Value(reviewScheduleId)),
      );

  Future<ReviewScheduleCatalog> loadCatalog() => watchCatalog().first;

  /// Re-emitted whenever a review schedule, the global choice or a group choice
  /// (review schedule or end of sequence) changes.
  Stream<ReviewScheduleCatalog> watchCatalog() {
    final query = _database.customSelect(
      'SELECT 1',
      readsFrom: {
        _database.reviewSchedules,
        _database.appSettings,
        _database.cardGroups,
      },
    );
    return query.watch().asyncMap((_) => _readCatalog());
  }

  Future<ReviewScheduleCatalog> _readCatalog() =>
      _database.transaction(() async {
        final reviewSchedules = await _database
            .select(_database.reviewSchedules)
            .get();
        final settings = await _database
            .select(_database.appSettings)
            .getSingle();
        final groups = await _database.select(_database.cardGroups).get();
        return ReviewScheduleCatalog(
          reviewSchedulesById: {
            for (final reviewSchedule in reviewSchedules)
              reviewSchedule.id: reviewSchedule,
          },
          globalReviewScheduleId: settings.globalReviewScheduleId,
          groupReviewScheduleIds: {
            for (final group in groups) group.id: group.reviewScheduleId,
          },
          groupSequenceEnds: {
            for (final group in groups) group.id: group.sequenceEnd,
          },
        );
      });
}
