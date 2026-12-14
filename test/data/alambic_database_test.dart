import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/domain/cards/card_state.dart';
import 'package:alambic/domain/review_schedules/built_in_review_schedule_key.dart';
import 'package:alambic/domain/review_schedules/built_in_review_schedules.dart';
import 'package:alambic/domain/reviews/review_outcome.dart';
import 'package:alambic/domain/reviews/review_source.dart';

void main() {
  late AlambicDatabase database;

  setUp(() {
    database = AlambicDatabase(NativeDatabase.memory());
  });

  tearDown(() => database.close());

  test(
    'a new database ships Standard and Intensive, Standard as global',
    () async {
      final reviewSchedules = await database
          .select(database.reviewSchedules)
          .get();
      expect(
        reviewSchedules.map((reviewSchedule) => reviewSchedule.builtInKey),
        [BuiltInReviewScheduleKey.standard, BuiltInReviewScheduleKey.intensive],
      );
      expect(
        reviewSchedules.first.intervals,
        BuiltInReviewSchedules.standard.intervals,
      );
      final settings = await database.select(database.appSettings).getSingle();
      expect(settings.globalReviewScheduleId, reviewSchedules.first.id);
    },
  );

  Future<int> insertGroup() async {
    final settings = await database.select(database.appSettings).getSingle();
    return database
        .into(database.cardGroups)
        .insert(
          CardGroupsCompanion.insert(
            name: 'Capitals',
            reviewScheduleId: settings.globalReviewScheduleId,
            createdAt: DateTime(2026, 11, 10),
          ),
        );
  }

  Future<int> insertCard(int groupId) => database
      .into(database.flashcards)
      .insert(
        FlashcardsCompanion.insert(
          groupId: groupId,
          frontText: const Value('Mongolia'),
          backText: const Value('Ulaanbaatar'),
          createdAt: DateTime(2026, 11, 10),
          state: CardState.pending,
        ),
      );

  test('deleting a group deletes its cards', () async {
    final groupId = await insertGroup();
    final cardId = await insertCard(groupId);
    await (database.delete(
      database.cardGroups,
    )..where((group) => group.id.equals(groupId))).go();
    final cards = await (database.select(
      database.flashcards,
    )..where((card) => card.id.equals(cardId))).get();
    expect(cards, isEmpty);
  });

  test('deleting a card deletes its history', () async {
    final cardId = await insertCard(await insertGroup());
    await database
        .into(database.reviewRecords)
        .insert(
          ReviewRecordsCompanion.insert(
            cardId: cardId,
            reviewedAt: DateTime(2026, 11, 10),
            outcome: ReviewOutcome.correct,
            isBonus: false,
            source: ReviewSource.session,
          ),
        );
    await (database.delete(
      database.flashcards,
    )..where((card) => card.id.equals(cardId))).go();
    expect(await database.select(database.reviewRecords).get(), isEmpty);
  });
}
