import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/review_schedules/review_schedule_service.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/review_schedule_repository.dart';
import 'package:alambic/domain/review_schedules/built_in_review_schedule_key.dart';
import 'package:alambic/domain/review_schedules/interval_unit.dart';
import 'package:alambic/domain/review_schedules/review_schedule_interval.dart';

import '../support/test_database.dart';

void main() {
  late AlambicDatabase database;
  late ReviewScheduleRepository reviewSchedules;
  late ReviewScheduleService service;

  setUp(() {
    database = openTestDatabase();
    reviewSchedules = ReviewScheduleRepository(database);
    service = ReviewScheduleService(reviewSchedules, GroupRepository(database));
  });

  tearDown(() => database.close());

  test(
    'a new review schedule starts from Standard and is not a shipped one',
    () async {
      final id = await service.save(service.newDraft('Evening review'));
      final stored = await reviewSchedules.getById(id);
      expect(stored.name, 'Evening review');
      expect(stored.builtInKey, isNull);
      expect(stored.intervals, hasLength(6));
    },
  );

  test('saving a stored review schedule updates it in place', () async {
    final standard = (await reviewSchedules.loadCatalog()).globalReviewSchedule;
    await service.save(
      standard.copyWith(
        intervals: const [ReviewScheduleInterval(3, IntervalUnit.day)],
      ),
    );
    final stored = await reviewSchedules.getById(standard.id);
    expect(stored.intervals, const [
      ReviewScheduleInterval(3, IntervalUnit.day),
    ]);
    expect(stored.builtInKey, BuiltInReviewScheduleKey.standard);
  });

  test('duplicating keeps every rule under a new name', () async {
    final standard = (await reviewSchedules.loadCatalog()).globalReviewSchedule;
    final copyId = await service.duplicate(standard, 'Standard (copy)');
    final copy = await reviewSchedules.getById(copyId);
    expect(copy.id, isNot(standard.id));
    expect(copy.name, 'Standard (copy)');
    expect(copy.builtInKey, isNull);
    expect(copy.intervals, standard.intervals);
    expect(copy.failureBehavior, standard.failureBehavior);
  });

  test('a review schedule needs a name and at least one step', () async {
    final draft = service.newDraft('Vide');
    expect(() => service.save(draft.copyWith(name: ' ')), throwsArgumentError);
    expect(
      () => service.save(draft.copyWith(intervals: const [])),
      throwsArgumentError,
    );
  });
}
