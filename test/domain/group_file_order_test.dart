import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/cards/card_state.dart';
import 'package:alambic/domain/groups/group_file_order.dart';

import 'test_cards.dart';

void main() {
  test('introduced cards come first by creation, then the queue in order', () {
    final cards = [
      testCard(id: 5, state: CardState.pending, queuePosition: 0),
      testCard(id: 4),
      testCard(id: 3, state: CardState.pending, queuePosition: -1),
      testCard(id: 2, state: CardState.completed),
      testCard(id: 1, state: CardState.pending, queuePosition: 7),
    ];

    expect(GroupFileOrder.of(cards).map((card) => card.id), [2, 4, 3, 5, 1]);
  });

  test('a group with no card has an empty order', () {
    expect(GroupFileOrder.of(const []), isEmpty);
  });
}
