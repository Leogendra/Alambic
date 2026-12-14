import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/review_schedule_repository.dart';
import 'package:alambic/domain/review_schedules/built_in_review_schedule_key.dart';

void main() {
  late AlambicDatabase database;
  late ReviewScheduleRepository reviewSchedules;
  late GroupRepository groups;
  late CardRepository cards;
  late int standardId;
  late int intensiveId;
  late int groupId;

  setUp(() async {
    database = AlambicDatabase(NativeDatabase.memory());
    reviewSchedules = ReviewScheduleRepository(database);
    groups = GroupRepository(database);
    cards = CardRepository(database);
    final catalog = await reviewSchedules.loadCatalog();
    standardId = catalog.reviewSchedulesById.values
        .firstWhere(
          (reviewSchedule) =>
              reviewSchedule.builtInKey == BuiltInReviewScheduleKey.standard,
        )
        .id;
    intensiveId = catalog.reviewSchedulesById.values
        .firstWhere(
          (reviewSchedule) =>
              reviewSchedule.builtInKey == BuiltInReviewScheduleKey.intensive,
        )
        .id;
    groupId = await groups.create('Capitals', DateTime(2026, 11, 10));
  });

  tearDown(() => database.close());

  Future<int> createCard() => cards.insertCard(
    groupId: groupId,
    frontText: 'Mongolia',
    frontImagePath: null,
    backText: 'Ulaanbaatar',
    backImagePath: null,
    createdAt: DateTime(2026, 11, 10),
    queuePosition: 0,
  );

  Future<int> reviewScheduleIdOfCard(int cardId) async {
    final catalog = await reviewSchedules.loadCatalog();
    final card = await cards.getCard(cardId);
    return catalog.reviewScheduleForGroup(card.groupId).id;
  }

  test(
    'a new group follows the global review schedule of the moment',
    () async {
      final cardId = await createCard();
      expect((await groups.find(groupId))!.reviewScheduleId, standardId);
      expect(await reviewScheduleIdOfCard(cardId), standardId);

      await reviewSchedules.setGlobalReviewScheduleId(intensiveId);
      final later = await groups.create('Later', DateTime(2026, 11, 11));

      expect((await groups.find(later))!.reviewScheduleId, intensiveId);
    },
  );

  test(
    'changing the global review schedule leaves the existing groups alone',
    () async {
      final cardId = await createCard();
      await reviewSchedules.setGlobalReviewScheduleId(intensiveId);
      expect(await reviewScheduleIdOfCard(cardId), standardId);
    },
  );

  test('the review schedule of a group is the one it was given', () async {
    final cardId = await createCard();
    await groups.setReviewSchedule(groupId, intensiveId);
    expect(await reviewScheduleIdOfCard(cardId), intensiveId);
    await groups.setReviewSchedule(groupId, standardId);
    expect(await reviewScheduleIdOfCard(cardId), standardId);
  });
}
