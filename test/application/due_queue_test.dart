import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/reviews/due_queue.dart';
import 'package:alambic/domain/cards/card_state.dart';
import 'package:alambic/domain/cards/flashcard.dart';
import 'package:alambic/domain/scheduling/due_policy.dart';
import 'package:alambic/domain/scheduling/scheduling_calendar.dart';

import '../domain/test_cards.dart';

void main() {
  const queue = DueQueue(DuePolicy(SchedulingCalendar()));
  final now = DateTime(2026, 11, 10, 15);

  List<int> idsOf(List<Flashcard> cards) => [
    for (final item in queue.build(cards, now)) item.card.id,
  ];

  test('the due cards, earliest due first, the later days left out', () {
    final cards = [
      testCard(id: 1, dueAt: DateTime(2026, 11, 10, 12)),
      testCard(id: 2, dueAt: DateTime(2026, 11, 11, 12)),
      testCard(id: 3, dueAt: DateTime(2026, 11, 8, 12)),
      testCard(id: 4, dueAt: DateTime(2026, 11, 10, 18)),
    ];
    expect(idsOf(cards), [3, 1, 4]);
  });

  test('cards due at the same moment keep their creation order', () {
    final dueAt = DateTime(2026, 11, 10, 12);
    final cards = [
      for (final id in [5, 2, 4, 1, 3]) testCard(id: id, dueAt: dueAt),
    ];
    expect(idsOf(cards), [1, 2, 3, 4, 5]);
  });

  test('pending and acquired cards are left out', () {
    final cards = [
      testCard(id: 1, state: CardState.pending, queuePosition: 1),
      testCard(id: 2, state: CardState.completed),
      testCard(id: 3, dueAt: DateTime(2026, 11, 10, 12)),
    ];
    expect(idsOf(cards), [3]);
  });

  test('a card answered today waits for its moment', () {
    final cards = [
      testCard(
        id: 1,
        dueAt: DateTime(2026, 11, 10, 17),
        lastReviewedAt: DateTime(2026, 11, 10, 14),
      ),
      testCard(
        id: 2,
        dueAt: DateTime(2026, 11, 10, 14, 30),
        lastReviewedAt: DateTime(2026, 11, 10, 14),
      ),
    ];
    expect(idsOf(cards), [2]);
  });
}
