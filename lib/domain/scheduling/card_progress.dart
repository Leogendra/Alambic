import '../cards/card_state.dart';
import '../cards/flashcard.dart';
import '../groups/sequence_end.dart';
import '../review_schedules/review_schedule.dart';
import '../review_schedules/review_schedule_interval.dart';

/// Where a card stands in the sequence of its review schedule.
sealed class CardProgress {
  const CardProgress();

  /// The step is read against the current sequence: a step kept from a longer
  /// one counts as the last step. A completed card stays past the sequence
  /// whatever its length, and waits the remanence interval its group gives
  /// after [reviewSchedule].
  factory CardProgress.of(
    Flashcard card,
    ReviewSchedule reviewSchedule,
    SequenceEnd end,
  ) {
    if (card.state == CardState.completed) {
      return RemanenceProgress(
        sequenceLength: reviewSchedule.sequenceLength,
        interval: end.remanenceAfter(reviewSchedule),
      );
    }
    final step = reviewSchedule.clampStep(card.step);
    return step == null
        ? const NewProgress()
        : SequenceProgress(
            step: step,
            sequenceLength: reviewSchedule.sequenceLength,
            interval: reviewSchedule.intervals[step],
          );
  }
}

/// Never answered.
final class NewProgress extends CardProgress {
  const NewProgress();
}

/// At [step] of a sequence of [sequenceLength] steps, waiting [interval].
final class SequenceProgress extends CardProgress {
  const SequenceProgress({
    required this.step,
    required this.sequenceLength,
    required this.interval,
  });

  final int step;
  final int sequenceLength;
  final ReviewScheduleInterval interval;
}

/// Past the [sequenceLength] steps of the sequence, coming back every
/// [interval].
final class RemanenceProgress extends CardProgress {
  const RemanenceProgress({
    required this.sequenceLength,
    required this.interval,
  });

  final int sequenceLength;
  final ReviewScheduleInterval interval;
}
