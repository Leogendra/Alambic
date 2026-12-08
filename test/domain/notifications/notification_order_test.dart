import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/cards/flashcard.dart';
import 'package:alambic/domain/notifications/notification_order.dart';

import '../test_cards.dart';

void main() {
  final day = DateTime(2026, 11, 10);

  /// Three groups of four cards, created group after group.
  final cards = [
    for (final groupId in [1, 2, 3])
      for (var index = 0; index < 4; index++)
        testCard(id: groupId * 10 + index, groupId: groupId),
  ];

  List<int> idsOf(List<Flashcard> cards) => [for (final card in cards) card.id];

  List<int> groupsOf(List<Flashcard> cards) => [
    for (final card in cards) card.groupId,
  ];

  /// Whether the cards of each group follow one another.
  bool keepsGroupsTogether(List<Flashcard> cards) {
    final groups = groupsOf(cards);
    final seen = <int>{};
    for (final (index, groupId) in groups.indexed) {
      if (index > 0 && groups[index - 1] != groupId && !seen.add(groupId)) {
        return false;
      }
      seen.add(groupId);
    }
    return true;
  }

  for (final mixGroups in [false, true]) {
    group(mixGroups ? 'groups mixed' : 'groups kept apart', () {
      List<Flashcard> sort(Iterable<Flashcard> cards, [DateTime? on]) =>
          NotificationOrder.sort(cards, day: on ?? day, mixGroups: mixGroups);

      test('is the same all day, whatever order the cards come in', () {
        expect(idsOf(sort(cards.reversed)), idsOf(sort(cards)));
      });

      test('is not the order of creation', () {
        expect(idsOf(sort(cards)), isNot(idsOf(cards)));
      });

      test('changes from one day to the next', () {
        expect(
          idsOf(sort(cards, DateTime(2026, 11, 11))),
          isNot(idsOf(sort(cards))),
        );
      });

      test('keeps the others in place when a card leaves', () {
        final sorted = sort(cards);
        final left = sorted[3];
        expect(
          idsOf(sort(cards.where((card) => card != left))),
          idsOf(sorted)..remove(left.id),
        );
      });
    });
  }

  test('kept apart, the groups come one after the other in a random '
      'order', () {
    final sorted = NotificationOrder.sort(cards, day: day, mixGroups: false);
    expect(keepsGroupsTogether(sorted), isTrue);
    final orders = {
      for (var offset = 0; offset < 10; offset++)
        groupsOf(
          NotificationOrder.sort(
            cards,
            day: day.add(Duration(days: offset)),
            mixGroups: false,
          ),
        ).toSet().join(),
    };
    expect(orders.length, greaterThan(1));
  });

  test('mixed, the cards of the groups are interleaved', () {
    expect(
      keepsGroupsTogether(
        NotificationOrder.sort(cards, day: day, mixGroups: true),
      ),
      isFalse,
    );
  });
}
