import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/anki/anki_cloze.dart';

void main() {
  const text = '{{c1::Paris::city}} is in {{c2::France}}';

  test('hides the gap asked, behind its hint, and fills the others', () {
    expect(AnkiCloze.question(text, 1), '[city] is in France');
    expect(AnkiCloze.question(text, 2), 'Paris is in [...]');
    expect(AnkiCloze.answer(text, 1), 'Paris is in France');
  });

  test('gives nothing for a gap the text does not have', () {
    expect(AnkiCloze.question(text, 3), '');
    expect(AnkiCloze.answer('no gap', 1), '');
  });

  test('hides together the gaps of one number', () {
    expect(AnkiCloze.question('{{c1::a}} {{c1::b}} c', 1), '[...] [...] c');
  });

  test('reads a gap inside another', () {
    const nested = '{{c1::the {{c2::big}} cat}} sat';
    expect(AnkiCloze.question(nested, 1), '[...] sat');
    expect(AnkiCloze.question(nested, 2), 'the [...] cat sat');
    expect(AnkiCloze.answer(nested, 2), 'the big cat sat');
  });

  test('reads a gap shared by several cards', () {
    expect(AnkiCloze.question('{{c1,3::a}} {{c2::b}}', 3), '[...] b');
  });

  test('keeps stray braces and an unclosed gap as they are', () {
    expect(AnkiCloze.answer('a}} {{c1::b}}', 1), 'a}} b');
    expect(AnkiCloze.answer('{{c1::a}} {{c2::b', 1), 'a {{c2::b');
  });

  test('tells the areas of an image from the words', () {
    expect(
      AnkiCloze.isImageOcclusion('{{c1::image-occlusion:rect:left=.1}}'),
      isTrue,
    );
    expect(AnkiCloze.isImageOcclusion(text), isFalse);
  });
}
