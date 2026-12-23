import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/group_import/csv/csv_layout.dart';
import 'package:alambic/data/group_import/csv/csv_separator.dart';
import 'package:alambic/data/group_import/csv/csv_table.dart';

void main() {
  final table = CsvTable.parse(
    'word,,meaning\n'
    'casa,la casa es grande,house\n'
    'perro,,dog\n'
    'gato,el gato duerme',
    CsvSeparator.comma,
  );

  List<(String?, String?)> cardsOf(CsvLayout layout) => [
    for (final card in layout.groupOf(table, name: 'Spanish').cards)
      (card.frontText, card.backText),
  ];

  test('takes the first two columns by default', () {
    final group = const CsvLayout().groupOf(table, name: 'Spanish');

    expect(group.name, 'Spanish');
    expect(cardsOf(const CsvLayout()), [
      ('casa', 'la casa es grande'),
      ('gato', 'el gato duerme'),
    ]);
    expect(group.skippedCards, 2);
  });

  test('leaves out the row of the titles, without counting it', () {
    final layout = const CsvLayout().withTitles(hasTitles: true).withBack(2);

    expect(cardsOf(layout), [('casa', 'house'), ('perro', 'dog')]);
    expect(layout.groupOf(table, name: '').skippedCards, 1);
  });

  test('swaps the faces when one takes the column of the other', () {
    final byFront = const CsvLayout().withFront(1);
    final byBack = const CsvLayout().withBack(0);

    for (final layout in [byFront, byBack]) {
      expect((layout.frontColumn, layout.backColumn), (1, 0));
    }
  });

  test('names a column by its title, and shows its first text', () {
    const plain = CsvLayout();
    final titled = plain.withTitles(hasTitles: true);

    expect(plain.titleOf(table, 0), isNull);
    expect(titled.titleOf(table, 0), 'word');
    expect(titled.titleOf(table, 1), isNull);
    expect(plain.exampleOf(table, 0), 'word');
    expect(titled.exampleOf(table, 0), 'casa');
    expect(titled.exampleOf(table, 7), '');
  });
}
