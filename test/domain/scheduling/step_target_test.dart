import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/cards/card_state.dart';
import 'package:alambic/domain/scheduling/sequence_step.dart';
import 'package:alambic/domain/scheduling/step_target.dart';

import '../test_cards.dart';
import '../test_groups.dart';
import '../test_review_schedules.dart';

void main() {
  test('the queue first, then each step, then the end of the sequence', () {
    expect(StepTarget.allOf(standardReviewSchedule), [
      const PendingTarget(),
      for (var step = 0; step < standardReviewSchedule.sequenceLength; step++)
        StepIndexTarget(step),
      const SequenceEndTarget(),
    ]);
  });

  test('a card stands at its target; a new introduced card at none', () {
    StepTarget? of(CardState state, {int? step}) => StepTarget.of(
      testCard(state: state, step: step),
      standardReviewSchedule,
    );
    expect(of(CardState.pending), const PendingTarget());
    expect(of(CardState.active, step: 2), const StepIndexTarget(2));
    expect(
      of(CardState.active, step: 40),
      StepIndexTarget(standardReviewSchedule.lastStep),
      reason: 'a step kept from a longer sequence counts as the last one',
    );
    expect(of(CardState.completed), const SequenceEndTarget());
    expect(of(CardState.active), isNull);
  });

  test('the end of the sequence follows the group', () {
    expect(
      const SequenceEndTarget().reached(standardReviewSchedule, remanence()),
      isA<RemanenceReached>(),
    );
    expect(
      const SequenceEndTarget().reached(standardReviewSchedule, acquiredEnd),
      isA<AcquiredReached>(),
    );
  });
}
