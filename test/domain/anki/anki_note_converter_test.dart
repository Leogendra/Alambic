import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/anki/anki_card_template.dart';
import 'package:alambic/domain/anki/anki_note_converter.dart';
import 'package:alambic/domain/anki/anki_note_type.dart';
import 'package:alambic/domain/anki/converted_note.dart';

const _answerLine = '{{FrontSide}}\n\n<hr id=answer>\n\n';

void main() {
  final converter = AnkiNoteConverter(hasImage: {'flag.png'}.contains);

  AnkiNoteType type(
    List<String> fieldNames,
    List<(String, String)> templates, {
    bool isCloze = false,
  }) => AnkiNoteType(
    isCloze: isCloze,
    fieldNames: fieldNames,
    templates: [
      for (final (front, back) in templates)
        AnkiCardTemplate(front: front, back: back),
    ],
  );

  final basic = type(
    ['Front', 'Back'],
    [('{{Front}}', '$_answerLine{{Back}}')],
  );
  final reversed = type(
    ['Front', 'Back', 'Add Reverse'],
    [
      ('{{Front}}', '$_answerLine{{Back}}'),
      ('{{#Add Reverse}}{{Back}}{{/Add Reverse}}', '$_answerLine{{Front}}'),
    ],
  );
  final cloze = type(
    ['Text', 'Extra'],
    [('{{cloze:Text}}', '{{cloze:Text}}<br>\n{{Extra}}')],
    isCloze: true,
  );

  /// The texts of the faces of the cards kept.
  List<(String, String)> faces(ConvertedNote note) => [
    for (final card in note.cards) (card.front.text, card.back.text),
  ];

  test('takes the back after the answer line', () {
    final note = converter.convert(basic, ['hola', '<b>hello</b>'], [0]);

    expect(faces(note), [('hola', 'hello')]);
    expect(note.skippedCards, 0);
  });

  test('takes the whole answer without its question when it has no line', () {
    final noLine = type(
      ['Front', 'Back'],
      [('{{Front}}', '{{FrontSide}}<br>{{Back}}')],
    );
    final lineLast = type(
      ['Front', 'Back'],
      [('{{Front}}', '{{Back}}<hr id="answer">')],
    );

    expect(faces(converter.convert(noLine, ['a', 'b'], [0])), [('a', 'b')]);
    expect(faces(converter.convert(lineLast, ['a', 'b'], [0])), [('a', 'b')]);
  });

  test('follows the template, not the order of the fields', () {
    final custom = type(
      ['Rank', 'Word', 'Meaning', 'Example'],
      [
        (
          '<div>{{Word}}</div>',
          '$_answerLine{{Meaning}}'
              '{{#Example}}<br>Ex: {{Example}}{{/Example}}'
              '{{^Example}}<br>No example{{/Example}}',
        ),
      ],
    );

    expect(
      faces(converter.convert(custom, ['12', 'gato', 'cat', 'el gato'], [0])),
      [('gato', 'cat\nEx: el gato')],
    );
    expect(
      faces(converter.convert(custom, ['12', 'gato', 'cat', '<br>'], [0])),
      [('gato', 'cat\nNo example')],
    );
  });

  test('hides a section inside a hidden one', () {
    final nested = type(
      ['A', 'B', 'C'],
      [('{{A}}{{#B}} b{{#C}} c{{/C}}{{/B}}', '$_answerLine{{C}}')],
    );

    expect(faces(converter.convert(nested, ['a', '', 'c'], [0])), [('a', 'c')]);
  });

  test('keeps one card of two that mirror each other', () {
    final note = converter.convert(reversed, ['ser', 'to be', 'y'], [0, 1]);

    expect(faces(note), [('ser', 'to be')]);
    expect(note.skippedCards, 0);
  });

  test('keeps two cards that do not mirror each other', () {
    final verb = type(
      ['Verb', 'Past', 'Meaning'],
      [
        ('{{Verb}}', '$_answerLine{{Past}}'),
        ('{{Verb}} ?', '$_answerLine{{Meaning}}'),
      ],
    );

    expect(faces(converter.convert(verb, ['go', 'went', 'move'], [0, 1])), [
      ('go', 'went'),
      ('go ?', 'move'),
    ]);
  });

  test('makes a card of each gap', () {
    final note = converter.convert(
      cloze,
      ['{{c1::Paris}} is in {{c2::France::country}}', 'Europe'],
      [0, 1],
    );

    expect(faces(note), [
      ('[...] is in France', 'Paris is in France\nEurope'),
      ('Paris is in [country]', 'Paris is in France\nEurope'),
    ]);
  });

  test('shows what is asked to be typed or on demand on the answer only', () {
    final typed = type(
      ['Front', 'Back', 'Hint'],
      [
        (
          '{{Front}} {{type:Back}} {{hint:Hint}}',
          '{{Front}}<hr id=answer>{{type:Back}} {{hint:Hint}}',
        ),
      ],
    );
    final typedCloze = type(
      ['Text'],
      [
        (
          '{{cloze:Text}} {{type:cloze:Text}}',
          '{{cloze:Text}}<br>{{type:cloze:Text}}',
        ),
      ],
      isCloze: true,
    );

    expect(faces(converter.convert(typed, ['q', 'a', 'h'], [0])), [
      ('q', 'a h'),
    ]);
    expect(faces(converter.convert(typedCloze, ['x {{c1::y}}'], [0])), [
      ('x [...]', 'x y'),
    ]);
  });

  test('keeps the reading of an ideogram off the side that asks it', () {
    final japanese = type(
      ['Word'],
      [('{{kanji:Word}}', '$_answerLine{{kana:Word}}')],
    );

    expect(faces(converter.convert(japanese, ['日本[にほん] 語[ご]'], [0])), [
      ('日本語', 'にほんご'),
    ]);
  });

  test('leaves out a spoken field and the marks that name no field', () {
    final spoken = type(
      ['Front', 'Back'],
      [
        (
          '{{Deck}}{{Tags}}{{Front}}{{tts en_US:Front}}',
          '$_answerLine{{Back}}',
        ),
      ],
    );

    expect(faces(converter.convert(spoken, ['a', 'b'], [0])), [('a', 'b')]);
  });

  test('takes the image of a field, not the one drawn by the template', () {
    final decorated = type(
      ['Front', 'Image'],
      [('<img src="flag.png">{{Front}}', '$_answerLine{{Image}}')],
    );

    final card = converter
        .convert(decorated, ['Peru', '<img src="flag.png">'], [0])
        .cards
        .single;

    expect((card.front.text, card.front.image), ('Peru', null));
    expect((card.back.text, card.back.image), ('', 'flag.png'));
  });

  test('counts the cards with nothing to ask', () {
    int skipped(ConvertedNote note) {
      expect(note.cards, isEmpty);
      return note.skippedCards;
    }

    expect(skipped(converter.convert(basic, ['[sound:a.mp3]', 'a'], [0])), 1);
    expect(skipped(converter.convert(basic, ['a', ''], [0])), 1);
    expect(skipped(converter.convert(basic, ['a', 'a'], [0])), 1);
    expect(skipped(converter.convert(basic, ['a'], [0])), 1);
    expect(skipped(converter.convert(basic, ['a', 'b'], [4])), 1);
  });

  test('counts the cards that hide areas of an image', () {
    final note = converter.convert(
      cloze,
      [
        '{{c1::image-occlusion:rect:left=.1}}{{c2::image-occlusion:rect:left=.2}}',
        '<img src="flag.png">',
      ],
      [0, 1],
    );

    expect(note.cards, isEmpty);
    expect(note.skippedCards, 2);
  });
}
