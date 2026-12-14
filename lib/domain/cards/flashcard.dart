import 'card_face.dart';
import 'card_side.dart';
import 'card_state.dart';

/// A front / back card of a group, with its single progression: whichever
/// face is asked, the card has one step, one due date and one history. It
/// has no review schedule of its own: it follows the review schedule of its group.
class Flashcard {
  const Flashcard({
    required this.id,
    required this.groupId,
    required this.frontText,
    required this.frontImagePath,
    required this.backText,
    required this.backImagePath,
    required this.createdAt,
    required this.state,
    required this.step,
    required this.dueAt,
    required this.lastReviewedAt,
    required this.notifiedAt,
    required this.remindAt,
    required this.queuePosition,
  });

  final int id;
  final int groupId;
  final String? frontText;
  final String? frontImagePath;
  final String? backText;
  final String? backImagePath;
  final DateTime createdAt;
  final CardState state;

  /// Index, in the review schedule sequence, of the interval currently waited.
  /// `null` while the card has never been answered, and once
  /// [CardState.completed].
  final int? step;

  /// `null` while [CardState.pending], and once [CardState.completed] in a
  /// group whose cards are then acquired.
  final DateTime? dueAt;
  final DateTime? lastReviewedAt;

  /// When a notification was last shown for the current due date.
  final DateTime? notifiedAt;

  /// When the card is notified again, its notification having been swiped
  /// away. Pending only while later than [notifiedAt], see
  /// `NotificationTiming.swipeReminder`.
  final DateTime? remindAt;

  /// Rank in the queue of its group while [CardState.pending]; `null` once
  /// introduced.
  final int? queuePosition;

  CardFace get front => CardFace(text: frontText, imagePath: frontImagePath);

  CardFace get back => CardFace(text: backText, imagePath: backImagePath);

  CardFace face(CardSide side) => switch (side) {
    CardSide.front => front,
    CardSide.back => back,
  };

  /// Face shown as the question when [asked] is drawn.
  CardFace promptFor(CardSide asked) => face(asked);

  /// Face expected as the answer when [asked] is drawn.
  CardFace answerFor(CardSide asked) => face(asked.opposite);

  bool get isPending => state == CardState.pending;

  /// Past the last step, in a group that no longer brings it back.
  bool get isAcquired => state == CardState.completed && dueAt == null;

  /// Waits a due date: in its sequence or in remanence.
  bool get isScheduled => !isPending && dueAt != null;
}
