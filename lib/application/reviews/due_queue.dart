import '../../domain/cards/flashcard.dart';
import '../../domain/scheduling/due_policy.dart';
import 'due_item.dart';

/// Builds the list of cards to review now, earliest due first.
class DueQueue {
  const DueQueue(this._duePolicy);

  final DuePolicy _duePolicy;

  List<DueItem> build(List<Flashcard> cards, DateTime now) => [
    for (final card in cards)
      if (_duePolicy.isDueToday(card, now: now)) DueItem(card),
  ]..sort(_byDueAt);

  /// Cards due at the same moment keep their creation order.
  static int _byDueAt(DueItem first, DueItem second) {
    final order = first.card.dueAt!.compareTo(second.card.dueAt!);
    if (order != 0) {
      return order;
    } else {
      return first.card.id.compareTo(second.card.id);
    }
  }
}
