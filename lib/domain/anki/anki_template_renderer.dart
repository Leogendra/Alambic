import 'anki_cloze.dart';
import 'anki_note_type.dart';

/// Fills the templates of an Anki note type with the fields of a note, as
/// Anki does before it shows a card.
class AnkiTemplateRenderer {
  AnkiTemplateRenderer(this.noteType, List<String> fields)
    : _fields = {
        for (final (index, name) in noteType.fieldNames.indexed)
          name: index < fields.length ? fields[index] : '',
      };

  final AnkiNoteType noteType;
  final Map<String, String> _fields;

  static final RegExp _tag = RegExp(r'\{\{([^{}]*)\}\}');

  /// An image whose name is written in the template is the same on every card:
  /// it decorates them, and is not part of what they ask.
  static final RegExp _decoration = RegExp(
    r'<img\b[^>{}]*>',
    caseSensitive: false,
  );

  /// What a field may hold and still be empty for Anki.
  static final RegExp _blank = RegExp(
    r'^(?:\s|&nbsp;|</?(?:br|div)\s*/?>)*$',
    caseSensitive: false,
  );

  static final RegExp _furigana = RegExp(r' ?([^ >\[\]]+)\[([^\]]+)\]');

  /// The question of the card [ordinal], as HTML.
  String front(int ordinal) => _render(ordinal, isAnswer: false);

  /// The answer of the card [ordinal], as HTML, without the question it
  /// repeats through `{{FrontSide}}`.
  String back(int ordinal) => _render(ordinal, isAnswer: true);

  String _render(int ordinal, {required bool isAnswer}) {
    final template = noteType.templates[noteType.isCloze ? 0 : ordinal];
    final source = (isAnswer ? template.back : template.front).replaceAll(
      _decoration,
      '',
    );
    final output = StringBuffer();
    final shownSections = <bool>[];
    bool isShown() => shownSections.isEmpty || shownSections.last;
    var position = 0;
    for (final tag in _tag.allMatches(source)) {
      if (isShown()) {
        output.write(source.substring(position, tag.start));
      }
      position = tag.end;
      final name = tag.group(1)!.trim();
      if (name.startsWith('#')) {
        shownSections.add(isShown() && _isFilled(name.substring(1), ordinal));
      } else if (name.startsWith('^')) {
        shownSections.add(isShown() && !_isFilled(name.substring(1), ordinal));
      } else if (name.startsWith('/')) {
        if (shownSections.isNotEmpty) {
          shownSections.removeLast();
        }
      } else if (isShown()) {
        output.write(_value(name, ordinal, isAnswer: isAnswer));
      }
    }
    if (isShown()) {
      output.write(source.substring(position));
    }
    return output.toString();
  }

  /// Whether the section [name] shows: a field that is not blank, or `c2` on
  /// the card of gap 2.
  bool _isFilled(String name, int ordinal) {
    final field = _fields[name.trim()];
    if (field != null) {
      return !_blank.hasMatch(field);
    } else {
      return noteType.isCloze && name.trim() == 'c${ordinal + 1}';
    }
  }

  /// The value of the mark `filter:filter:Field`, the filters applying from
  /// the field outwards. A mark that names no field, such as `{{FrontSide}}`,
  /// `{{Tags}}` or `{{Deck}}`, gives nothing. Neither does the gap to type of a
  /// cloze card, which its text already fills on the answer.
  String _value(String mark, int ordinal, {required bool isAnswer}) {
    final parts = [for (final part in mark.split(':')) part.trim()];
    if (parts.contains('type') && parts.contains('cloze')) {
      return '';
    }
    var value = _fields[parts.last] ?? '';
    for (final filter in parts.reversed.skip(1)) {
      value = _filter(filter, value, ordinal, isAnswer: isAnswer);
    }
    return value;
  }

  /// What Anki asks to type or shows on demand would give the answer away on
  /// the question, so it is only written on the answer. An unknown filter
  /// comes from an add-on: the field is kept as it is.
  String _filter(
    String filter,
    String value,
    int ordinal, {
    required bool isAnswer,
  }) => switch (filter) {
    'cloze' =>
      isAnswer
          ? AnkiCloze.answer(value, ordinal + 1)
          : AnkiCloze.question(value, ordinal + 1),
    'type' || 'hint' => isAnswer ? value : '',
    'kanji' => value.replaceAllMapped(_furigana, (match) => match.group(1)!),
    'kana' => value.replaceAllMapped(_furigana, (match) => match.group(2)!),
    _ => filter.startsWith('tts') ? '' : value,
  };
}
