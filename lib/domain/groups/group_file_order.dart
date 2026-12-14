import '../cards/flashcard.dart';
import '../distillation/distillation_queue.dart';

/// The order in which the cards of a group go into its file, which is the
/// order of the queue of the group that imports it.
///
/// The cards already introduced come first, in their creation order: the
/// order in which the distillation introduced them is not kept, and creation
/// is the closest to it. The cards still in the queue follow, in their queue
/// order.
abstract final class GroupFileOrder {
  static List<Flashcard> of(List<Flashcard> cards) => [
    ...[
      for (final card in cards)
        if (!card.isPending) card,
    ]..sort((a, b) => a.id.compareTo(b.id)),
    ...DistillationQueue.inOrder(cards),
  ];
}
