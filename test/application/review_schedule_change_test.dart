import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/review_schedules/review_schedule_service.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/domain/groups/after_last_step.dart';
import 'package:alambic/data/repositories/review_schedule_repository.dart';
import 'package:alambic/domain/cards/card_state.dart';
import 'package:alambic/domain/cards/flashcard.dart';
import 'package:alambic/domain/review_schedules/built_in_review_schedule_key.dart';
import 'package:alambic/domain/review_schedules/interval_unit.dart';
import 'package:alambic/domain/review_schedules/review_schedule.dart';
import 'package:alambic/domain/review_schedules/review_schedule_interval.dart';
import 'package:alambic/domain/reviews/review_outcome.dart';
import 'package:alambic/domain/reviews/review_source.dart';
import 'package:alambic/domain/scheduling/card_progress.dart';
import 'package:alambic/domain/scheduling/card_schedule.dart';

import '../support/fixed_clock.dart';
import '../support/sample_data.dart';
import '../support/test_database.dart';

/// A change of review schedule, of the global review schedule or of the steps of a review schedule keeps
/// the step and the due date of every card; a step beyond a shorter sequence
/// counts as its last step.
void main() {
  late AlambicDatabase database;
  late FixedClock clock;
  late SampleServices samples;
  late CardRepository cards;
  late ReviewScheduleRepository reviewSchedules;
  late ReviewScheduleService reviewScheduleService;
  late int groupId;
  final dueAt = DateTime(2026, 11, 20, 12);

  setUp(() async {
    database = openTestDatabase();
    clock = FixedClock(sampleNow);
    samples = SampleServices(database, clock);
    cards = CardRepository(database);
    reviewSchedules = ReviewScheduleRepository(database);
    reviewScheduleService = ReviewScheduleService(
      reviewSchedules,
      GroupRepository(database),
    );
    groupId = await samples.groups.create('Capitals');
  });

  tearDown(() => database.close());

  Future<ReviewSchedule> shipped(BuiltInReviewScheduleKey key) async =>
      (await reviewSchedules.loadCatalog()).reviewSchedulesById.values
          .firstWhere((reviewSchedule) => reviewSchedule.builtInKey == key);

  /// A card of the group at [step] of Standard (3 mo for step 4), due on
  /// [dueAt].
  Future<int> cardAtStep(int step) async {
    final cardId = await samples.card('Peru', 'Lima', groupId: groupId);
    await cards.applySchedule(
      cardId,
      CardSchedule(state: CardState.active, step: step, dueAt: dueAt),
    );
    return cardId;
  }

  Future<CardProgress> progressOf(Flashcard card) async {
    final catalog = await reviewSchedules.loadCatalog();
    return CardProgress.of(
      card,
      catalog.reviewScheduleForGroup(card.groupId),
      catalog.sequenceEndForGroup(card.groupId),
    );
  }

  Future<void> expectKept(int cardId, {required int step}) async {
    final card = await cards.getCard(cardId);
    expect(card.step, step);
    expect(card.dueAt, dueAt);
    expect(card.state, CardState.active);
  }

  test(
    'changing the review schedule of a group keeps the step and the due date, '
    'the step now waits the interval of the new review schedule',
    () async {
      final cardId = await cardAtStep(4);
      final intensive = await shipped(BuiltInReviewScheduleKey.intensive);
      await samples.groups.setReviewSchedule(groupId, intensive.id);
      await expectKept(cardId, step: 4);
      final progress = await progressOf(await cards.getCard(cardId));
      expect((progress as SequenceProgress).step, 4);
      expect(progress.interval, intensive.intervals[4]);
    },
  );

  test('changing the global review schedule moves no existing group', () async {
    final cardId = await cardAtStep(2);
    final standard = await shipped(BuiltInReviewScheduleKey.standard);
    final intensive = await shipped(BuiltInReviewScheduleKey.intensive);
    await reviewScheduleService.setGlobalReviewSchedule(intensive.id);
    await expectKept(cardId, step: 2);
    final progress = await progressOf(await cards.getCard(cardId));
    expect((progress as SequenceProgress).interval, standard.intervals[2]);
  });

  group('a review schedule edited to fewer steps', () {
    const shorter = [
      ReviewScheduleInterval(1, IntervalUnit.day),
      ReviewScheduleInterval(3, IntervalUnit.day),
      ReviewScheduleInterval(1, IntervalUnit.week),
    ];

    setUp(() async {
      final standard = await shipped(BuiltInReviewScheduleKey.standard);
      await reviewScheduleService.save(standard.copyWith(intervals: shorter));
    });

    test('keeps the due date and brings the step back to the last', () async {
      final cardId = await cardAtStep(4);
      await expectKept(cardId, step: 4);
      final progress = await progressOf(await cards.getCard(cardId));
      expect((progress as SequenceProgress).step, 2);
      expect(progress.interval, shorter[2]);
    });

    test('answers from the last step', () async {
      await GroupRepository(database)
          .setAfterLastStep(groupId, AfterLastStep.remanence);
      final cardId = await cardAtStep(4);
      clock.now = DateTime(2026, 11, 20, 12, 5);
      await samples.reviews.answer(
        cardId,
        ReviewOutcome.correct,
        source: ReviewSource.session,
      );
      var card = await cards.getCard(cardId);
      expect(card.state, CardState.completed, reason: 'past the last step');
      expect(card.dueAt, DateTime(2027, 5, 19, 12));

      clock.now = DateTime(2027, 5, 19, 12, 5);
      await samples.reviews.answer(
        cardId,
        ReviewOutcome.again,
        source: ReviewSource.session,
      );
      card = await cards.getCard(cardId);
      expect(card.state, CardState.active);
      expect(card.step, 2, reason: 'one step back from the remanence');
      expect(card.dueAt, DateTime(2027, 5, 26, 12));
    });
  });

  test('a card in remanence stays in remanence, with its due date, on a '
      'shorter or a longer sequence', () async {
    final cardId = await samples.card('Peru', 'Lima', groupId: groupId);
    final remanenceDue = DateTime(2027, 5, 9, 12);
    await cards.applySchedule(
      cardId,
      CardSchedule(state: CardState.completed, step: null, dueAt: remanenceDue),
    );
    final standard = await shipped(BuiltInReviewScheduleKey.standard);
    for (final intervals in [
      const [ReviewScheduleInterval(1, IntervalUnit.day)],
      [
        ...standard.intervals,
        const ReviewScheduleInterval(1, IntervalUnit.year),
      ],
    ]) {
      await reviewScheduleService.save(standard.copyWith(intervals: intervals));
      final card = await cards.getCard(cardId);
      expect(card.state, CardState.completed);
      expect(card.dueAt, remanenceDue);
      expect(await progressOf(card), isA<RemanenceProgress>());
    }
  });

  test('an acquired card stays acquired', () async {
    final cardId = await samples.card('Peru', 'Lima', groupId: groupId);
    await cards.applySchedule(cardId, CardSchedule.acquired);
    await samples.groups.setReviewSchedule(
      groupId,
      (await shipped(BuiltInReviewScheduleKey.intensive)).id,
    );
    final card = await cards.getCard(cardId);
    expect(card.isAcquired, isTrue);
  });
}
