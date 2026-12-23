import 'anki_card_template.dart';

/// The shape of a family of Anki notes: the names of their fields and the
/// templates that make cards out of them.
class AnkiNoteType {
  const AnkiNoteType({
    required this.isCloze,
    required this.fieldNames,
    required this.templates,
  });

  /// A cloze type has a single template, and makes one card per numbered gap
  /// of the text instead of one per template.
  final bool isCloze;
  final List<String> fieldNames;
  final List<AnkiCardTemplate> templates;
}
