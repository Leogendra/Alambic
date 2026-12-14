import 'dart:math';

import '../groups/sequence_end.dart';
import '../review_schedules/failure_behavior.dart';
import '../review_schedules/review_schedule.dart';
import '../reviews/review_outcome.dart';
import 'card_progress.dart';
import 'sequence_step.dart';
import 'step_target.dart';

/// Walks the fixed interval sequence of a review schedule, then the end its group
/// chose.
///
/// The step is the index of the interval currently waited. A never answered
/// card has no step: a first "Correct" waits the first interval. Remanence
/// is one more step after the last one: a failure in remanence follows the
/// failure behaviour of the review schedule like any other step.
abstract final class SequenceEngine {
  /// The step reached from [progress], read against [reviewSchedule] by
  /// [CardProgress.of].
  static SequenceStep answer({
    required CardProgress progress,
    required ReviewOutcome outcome,
    required ReviewSchedule reviewSchedule,
    required SequenceEnd end,
  }) {
    assert(
      reviewSchedule.intervals.isNotEmpty,
      'A sequence needs one interval.',
    );
    return switch (outcome) {
      ReviewOutcome.correct => _afterSuccess(progress, reviewSchedule, end),
      ReviewOutcome.again => _afterFailure(progress, reviewSchedule, end),
    };
  }

  static SequenceStep _afterSuccess(
    CardProgress progress,
    ReviewSchedule reviewSchedule,
    SequenceEnd end,
  ) => switch (progress) {
    NewProgress() => _step(0, reviewSchedule),
    SequenceProgress(:final step) when step < reviewSchedule.lastStep => _step(
      step + 1,
      reviewSchedule,
    ),
    // Read at the answer, from the group in force at that moment.
    SequenceProgress() || RemanenceProgress() =>
      const SequenceEndTarget().reached(reviewSchedule, end),
  };

  static SequenceStep _afterFailure(
    CardProgress progress,
    ReviewSchedule reviewSchedule,
    SequenceEnd end,
  ) => switch ((reviewSchedule.failureBehavior, progress)) {
    (FailureBehavior.restart, _) ||
    (_, NewProgress()) => _step(0, reviewSchedule),
    (FailureBehavior.stepBack, SequenceProgress(:final step)) => _step(
      max(step - 1, 0),
      reviewSchedule,
    ),
    (FailureBehavior.stepBack, RemanenceProgress()) => _step(
      reviewSchedule.lastStep,
      reviewSchedule,
    ),
    (FailureBehavior.stay, SequenceProgress(:final step)) => _step(
      step,
      reviewSchedule,
    ),
    (FailureBehavior.stay, RemanenceProgress()) => RemanenceReached(
      end.remanenceAfter(reviewSchedule),
    ),
  };

  static SequenceStep _step(int step, ReviewSchedule reviewSchedule) =>
      StepIndexTarget(step).reached(reviewSchedule);
}
