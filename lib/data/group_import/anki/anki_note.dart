/// The cards that a note has in one deck: the note is what the user wrote,
/// its cards are what Anki asks from it.
class AnkiNote {
  const AnkiNote({
    required this.noteTypeId,
    required this.deckId,
    required this.fields,
    required this.ordinals,
  });

  final int noteTypeId;
  final int deckId;
  final List<String> fields;

  /// The rank of the template of each card, or of its gap for a cloze type.
  final List<int> ordinals;
}
