import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/cards/card_search_index.dart';
import 'package:alambic/domain/cards/flashcard.dart';

import '../test_cards.dart';

void main() {
  List<String?> backs(List<Flashcard> cards) =>
      cards.map((card) => card.backText).toList();

  test('ignores case and accents in both directions', () {
    final index = CardSearchIndex([
      testCard(id: 1, frontText: 'Égypte', backText: 'Le Caire'),
      testCard(id: 2, frontText: 'Moldavie', backText: 'Chișinău'),
      testCard(id: 3, frontText: 'Pérou', backText: 'Lima'),
    ]);

    expect(backs(index.search('egypte')), ['Le Caire']);
    expect(backs(index.search('ÉGYPTE')), ['Le Caire']);
    expect(backs(index.search('chisinau')), ['Chișinău']);
    expect(backs(index.search('Chișinău')), ['Chișinău']);
    expect(backs(index.search(' perou ')), ['Lima']);
  });

  test('finds a ligature from its letters and back', () {
    final index = CardSearchIndex([
      testCard(id: 1, frontText: 'cœur', backText: 'heart'),
      testCard(id: 2, frontText: 'oeil', backText: 'eye'),
    ]);

    expect(backs(index.search('coeur')), ['heart']);
    expect(backs(index.search('œil')), ['eye']);
  });

  test('reads the front and the back, skipping missing texts', () {
    final index = CardSearchIndex([
      testCard(id: 1, frontText: null, backText: 'Lima'),
      testCard(id: 2, frontText: 'Lima', backText: null),
      testCard(id: 3, frontText: 'Paris', backText: 'France'),
    ]);

    expect(index.search('lim').map((card) => card.id), [1, 2]);
  });

  test('keeps the order of the cards and stops at the limit', () {
    final index = CardSearchIndex([
      for (var id = 1; id <= CardSearchIndex.limit + 5; id++)
        testCard(id: id, frontText: 'card $id'),
    ]);

    final found = index.search('card');
    expect(found, hasLength(CardSearchIndex.limit));
    expect(found.first.id, 1);
    expect(found.last.id, CardSearchIndex.limit);
  });
}
