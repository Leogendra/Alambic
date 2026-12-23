import '../../group_file/group_file.dart';
import '../imported_group.dart';
import 'csv_table.dart';

/// Where the cards are in a [CsvTable]: by default one per row, its front in
/// the first column and its back in the second.
class CsvLayout {
  const CsvLayout({
    this.hasTitles = false,
    this.frontColumn = 0,
    this.backColumn = 1,
  });

  /// Whether the first row names the columns instead of being a card.
  final bool hasTitles;
  final int frontColumn;
  final int backColumn;

  CsvLayout withTitles({required bool hasTitles}) => CsvLayout(
    hasTitles: hasTitles,
    frontColumn: frontColumn,
    backColumn: backColumn,
  );

  /// The front in [column]. When the back was there, the two are swapped.
  CsvLayout withFront(int column) => CsvLayout(
    hasTitles: hasTitles,
    frontColumn: column,
    backColumn: column == backColumn ? frontColumn : backColumn,
  );

  /// The back in [column]. When the front was there, the two are swapped.
  CsvLayout withBack(int column) => CsvLayout(
    hasTitles: hasTitles,
    frontColumn: column == frontColumn ? backColumn : frontColumn,
    backColumn: column,
  );

  /// The title of [column], or `null` when it has none.
  String? titleOf(CsvTable table, int column) {
    final title = hasTitles ? _cell(table.rows.firstOrNull, column) : '';
    return title.isEmpty ? null : title;
  }

  /// The first text of [column] under its title, to recognise it by. Empty
  /// when the column holds none.
  String exampleOf(CsvTable table, int column) =>
      _cardRows(table)
          .map((row) => _cell(row, column))
          .firstWhere((text) => text.isNotEmpty, orElse: () => '');

  /// A card per row of [table]. A row whose front or back is empty is skipped.
  ImportedGroup groupOf(CsvTable table, {required String name}) {
    final cards = <GroupFileCard>[];
    var skippedCards = 0;
    for (final row in _cardRows(table)) {
      final front = _cell(row, frontColumn);
      final back = _cell(row, backColumn);
      if (front.isEmpty || back.isEmpty) {
        skippedCards++;
      } else {
        cards.add(GroupFileCard(frontText: front, backText: back));
      }
    }
    return ImportedGroup(name: name, cards: cards, skippedCards: skippedCards);
  }

  Iterable<List<String>> _cardRows(CsvTable table) =>
      table.rows.skip(hasTitles ? 1 : 0);

  static String _cell(List<String>? row, int column) =>
      row != null && column < row.length ? row[column] : '';
}
