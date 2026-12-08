import '../cards/flashcard.dart';

/// The order in which the due cards are notified, spread over a time range
/// and chained in a grouped reminder: random, so that no order (creation,
/// group, alphabet) hints at the answer. Kept apart, the groups come one
/// after the other, in a random order, each with its cards in a random
/// order; mixed, every card takes its own place.
///
/// The draw is fixed for a scheduling day. Each card is ranked by a hash of
/// the day and its id, rather than by shuffling the list: the planning, the
/// wake-ups and the chain compute the order again and again and must agree,
/// and a card leaving the list, once answered, must not move the others.
abstract final class NotificationOrder {
  static List<Flashcard> sort(
    Iterable<Flashcard> cards, {
    required DateTime day,
    required bool mixGroups,
  }) {
    final seed = _mix(day.year * 10000 + day.month * 100 + day.day);
    int byCard(Flashcard first, Flashcard second) =>
        _compare(seed, first.id, second.id);
    // Another hash for the groups, so that the first card of a group does
    // not tell where its group comes.
    int byGroup(Flashcard first, Flashcard second) =>
        _compare(_mix(seed + 1), first.groupId, second.groupId);
    return cards.toList()..sort(
      mixGroups
          ? byCard
          : (first, second) => switch (byGroup(first, second)) {
              0 => byCard(first, second),
              final order => order,
            },
    );
  }

  static int _compare(int seed, int first, int second) {
    final byRank = _mix(seed ^ first).compareTo(_mix(seed ^ second));
    return byRank != 0 ? byRank : first.compareTo(second);
  }

  /// The finalizer of MurmurHash3: neighbouring ids get unrelated ranks,
  /// and the same on every run, unlike `Object.hash`.
  static int _mix(int value) {
    var hash = value & 0xffffffff;
    hash = ((hash ^ (hash >> 16)) * 0x85ebca6b) & 0xffffffff;
    hash = ((hash ^ (hash >> 13)) * 0xc2b2ae35) & 0xffffffff;
    return hash ^ (hash >> 16);
  }
}
