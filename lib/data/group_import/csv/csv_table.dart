import 'dart:math';

import 'package:csv/csv.dart';

import 'csv_separator.dart';

/// The rows of a CSV file, as trimmed texts. Rows may have different lengths.
class CsvTable {
  /// Reads [text], leaving out the rows without any content.
  factory CsvTable.parse(String text, CsvSeparator separator) => CsvTable._([
    for (final row in CsvDecoder(
      fieldDelimiter: separator.character,
      skipEmptyLinesGreedy: true,
    ).convert(text))
      [for (final cell in row) (cell as String).trim()],
  ]);

  const CsvTable._(this.rows);

  /// Enough to tell the separator of a file without reading it four times.
  static const int _sampleLength = 64 * 1024;

  final List<List<String>> rows;

  int get columnCount => rows.fold(0, (count, row) => max(count, row.length));

  /// The separator that gives the same number of columns to the most rows of
  /// [text], or `null` when none splits half of them: a text with a comma here
  /// and there is not a table. The comma loses a tie, since it is the one that
  /// also punctuates texts.
  static CsvSeparator? separatorOf(String text) {
    final sample = text.substring(0, min(text.length, _sampleLength));
    CsvSeparator? best;
    var bestCount = 1;
    for (final separator in CsvSeparator.values) {
      final count = CsvTable.parse(sample, separator)._regularRowCount;
      if (count >= bestCount) {
        best = separator;
        bestCount = count;
      }
    }
    return best;
  }

  /// How many rows share the most common number of columns, from two up. Zero
  /// when most rows have a single one.
  int get _regularRowCount {
    final splitRows = rows.where((row) => row.length > 1);
    if (splitRows.length * 2 < rows.length) {
      return 0;
    }
    final rowCounts = <int, int>{};
    for (final row in splitRows) {
      rowCounts.update(row.length, (count) => count + 1, ifAbsent: () => 1);
    }
    return rowCounts.values.fold(0, max);
  }
}
