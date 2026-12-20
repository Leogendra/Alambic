import '../text/folded_text.dart';
import 'flashcard.dart';

/// Cards ready to be searched by their front or back, whatever the case and
/// the accents. The texts are folded once, when the index is built, so that
/// each typed letter only compares them.
class CardSearchIndex {
  CardSearchIndex(List<Flashcard> cards)
    : _entries = [
        for (final card in cards)
          (
            card: card,
            front: FoldedText.fold(card.frontText ?? ''),
            back: FoldedText.fold(card.backText ?? ''),
          ),
      ];

  final List<({Flashcard card, String front, String back})> _entries;

  static const int limit = 100;

  /// The first [limit] cards whose front or back holds [text], in the order
  /// the index was given.
  List<Flashcard> search(String text) {
    final wanted = FoldedText.fold(text.trim());
    return _entries
        .where(
          (entry) =>
              entry.front.contains(wanted) || entry.back.contains(wanted),
        )
        .map((entry) => entry.card)
        .take(limit)
        .toList();
  }
}
