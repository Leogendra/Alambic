import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/review_schedules/review_schedule_service.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/review_schedule_repository.dart';
import 'package:alambic/domain/cards/card_state.dart';
import 'package:alambic/domain/review_schedules/built_in_review_schedule_key.dart';
import 'package:alambic/domain/scheduling/card_schedule.dart';

import '../support/fixed_clock.dart';
import '../support/recording_schedule_listener.dart';
import '../support/sample_data.dart';
import '../support/test_database.dart';

void main() {
  late AlambicDatabase database;
  late SampleServices samples;
  late ReviewScheduleRepository reviewSchedules;
  late GroupRepository groups;
  late CardRepository cards;
  late RecordingScheduleListener listener;
  late ReviewScheduleService service;
  late int standardId;
  late int intensiveId;

  setUp(() async {
    database = openTestDatabase();
    samples = SampleServices(database, FixedClock(sampleNow));
    reviewSchedules = ReviewScheduleRepository(database);
    groups = GroupRepository(database);
    cards = CardRepository(database);
    listener = RecordingScheduleListener();
    service = ReviewScheduleService(reviewSchedules, groups, listener);
    final catalog = await reviewSchedules.loadCatalog();
    standardId = catalog.globalReviewScheduleId;
    intensiveId = catalog.reviewSchedulesById.values
        .firstWhere(
          (reviewSchedule) =>
              reviewSchedule.builtInKey == BuiltInReviewScheduleKey.intensive,
        )
        .id;
  });

  tearDown(() => database.close());

  test(
    'the groups that follow a deleted review schedule move to the default one, '
    'their cards keeping their steps and due dates',
    () async {
      final capitals = await samples.groups.create('Capitals');
      final spanish = await samples.groups.create('Spanish');
      await samples.groups.setReviewSchedule(capitals, intensiveId);
      await samples.groups.setReviewSchedule(spanish, intensiveId);
      final cardId = await samples.card('Peru', 'Lima', groupId: capitals);
      final dueAt = DateTime(2026, 11, 20, 12);
      await cards.applySchedule(
        cardId,
        CardSchedule(state: CardState.active, step: 4, dueAt: dueAt),
      );
      expect(
        (await reviewSchedules.loadCatalog()).groupCountFollowing(intensiveId),
        2,
      );

      await service.delete(intensiveId);

      final catalog = await reviewSchedules.loadCatalog();
      expect(catalog.reviewSchedulesById.keys, [standardId]);
      expect(catalog.reviewScheduleForGroup(capitals).id, standardId);
      expect((await groups.find(capitals))!.reviewScheduleId, standardId);
      expect((await groups.find(spanish))!.reviewScheduleId, standardId);
      final card = await cards.getCard(cardId);
      expect(card.step, 4);
      expect(card.dueAt, dueAt);
      expect(listener.changeCount, 1);
    },
  );

  test('the groups of other review schedules keep theirs', () async {
    final copyId = await service.duplicate(
      (await reviewSchedules.loadCatalog()).reviewSchedulesById[intensiveId]!,
      'Examen',
    );
    final capitals = await samples.groups.create('Capitals');
    final biology = await samples.groups.create('Biology');
    await samples.groups.setReviewSchedule(capitals, copyId);

    await service.delete(intensiveId);

    expect((await groups.find(capitals))!.reviewScheduleId, copyId);
    expect((await groups.find(biology))!.reviewScheduleId, standardId);
  });

  test('the default review schedule cannot be deleted', () async {
    final capitals = await samples.groups.create('Capitals');
    await samples.groups.setReviewSchedule(capitals, standardId);

    await expectLater(service.delete(standardId), throwsStateError);

    expect(
      (await reviewSchedules.loadCatalog()).reviewSchedulesById,
      hasLength(2),
    );
    expect((await groups.find(capitals))!.reviewScheduleId, standardId);
    expect(listener.changeCount, 0);
  });
}
