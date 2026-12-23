import 'anki_cloze.dart';
import 'anki_note_type.dart';
import 'anki_template_renderer.dart';
import 'card_face_content.dart';
import 'converted_note.dart';
import 'html_face_reader.dart';

/// Turns the cards of an Anki note into cards with a front and a back.
class AnkiNoteConverter {
  AnkiNoteConverter({required bool Function(String name) hasImage})
    : _reader = HtmlFaceReader(hasImage: hasImage);

  final HtmlFaceReader _reader;

  /// The line that Anki templates draw between the question and the answer.
  static final RegExp _answerLine = RegExp(
    r'''<hr\b[^>]*\bid\s*=\s*["']?answer\b[^>]*>''',
    caseSensitive: false,
  );

  /// Converts the cards [ordinals] of the note made of [fields]. An ordinal is
  /// the rank of the template of the card, or of its gap for a cloze type.
  ///
  /// A card that asks the other way round what a previous one asks is left
  /// out without being counted: a card of Alambic can be asked from either
  /// side. A card with an empty face, or the same content on both, has nothing
  /// to ask: it is counted as skipped, like the ones that hide areas of an
  /// image.
  ConvertedNote convert(
    AnkiNoteType type,
    List<String> fields,
    List<int> ordinals,
  ) {
    if (type.isCloze && fields.any(AnkiCloze.isImageOcclusion)) {
      return ConvertedNote(cards: const [], skippedCards: ordinals.length);
    }
    final renderer = AnkiTemplateRenderer(type, fields);
    final cards = <ConvertedCard>[];
    var skippedCards = 0;
    for (final ordinal in ordinals) {
      final isKnown = type.isCloze
          ? type.templates.isNotEmpty
          : ordinal < type.templates.length;
      final card = isKnown ? _card(renderer, ordinal) : null;
      if (card == null) {
        skippedCards++;
      } else if (!cards.contains(card) &&
          !cards.contains((front: card.back, back: card.front))) {
        cards.add(card);
      }
    }
    return ConvertedNote(cards: cards, skippedCards: skippedCards);
  }

  /// `null` when the card has nothing to ask.
  ConvertedCard? _card(AnkiTemplateRenderer renderer, int ordinal) {
    final front = _reader.read(renderer.front(ordinal));
    final back = _readBack(renderer.back(ordinal));
    return front.isEmpty || back.isEmpty || front == back
        ? null
        : (front: front, back: back);
  }

  /// What follows the answer line, or the whole answer when it has no such
  /// line or nothing after it.
  CardFaceContent _readBack(String html) {
    final line = _answerLine.firstMatch(html);
    final answer = line == null
        ? const CardFaceContent()
        : _reader.read(html.substring(line.end));
    return answer.isEmpty ? _reader.read(html) : answer;
  }
}
