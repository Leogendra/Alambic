import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/cards/card_state.dart';
import 'package:alambic/domain/cards/flashcard.dart';
import 'package:alambic/domain/scheduling/card_progress.dart';

import '../test_cards.dart';
import '../test_groups.dart';
import '../test_review_schedules.dart';

void main() {
  Flashcard answered({int? step}) => testCard(
    state: CardState.active,
    step: step,
    dueAt: DateTime(2026, 11, 20, 12),
    lastReviewedAt: DateTime(2026, 11, 10, 12),
  );

  test('reads the step and the interval it waits', () {
    final progress = CardProgress.of(
      answered(step: 3),
      standardReviewSchedule,
      remanence(),
    );
    expect(progress, isA<SequenceProgress>());
    progress as SequenceProgress;
    expect(progress.step, 3);
    expect(progress.sequenceLength, 6);
    expect(progress.interval.length, const Duration(days: 30));
  });

  test('a step beyond a shorter sequence counts as its last step', () {
    final clamped = CardProgress.of(
      answered(step: 3),
      shortSequence(),
      remanence(),
    );
    expect((clamped as SequenceProgress).step, 2);
  });

  test('a card never answered is new', () {
    final progress = CardProgress.of(
      answered(),
      standardReviewSchedule,
      remanence(),
    );
    expect(progress, isA<NewProgress>());
  });

  test('a card in remanence stays in remanence whatever the sequence', () {
    final card = testCard(
      state: CardState.completed,
      dueAt: DateTime(2027, 5, 9, 12),
    );
    for (final reviewSchedule in [
      shortSequence(),
      standardReviewSchedule,
      intensiveReviewSchedule,
    ]) {
      final progress = CardProgress.of(card, reviewSchedule, remanence());
      expect(progress, isA<RemanenceProgress>());
      expect(
        (progress as RemanenceProgress).interval.length,
        const Duration(days: 180),
      );
    }
  });
}
