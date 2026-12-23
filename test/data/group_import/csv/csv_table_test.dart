import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/group_import/csv/csv_separator.dart';
import 'package:alambic/data/group_import/csv/csv_table.dart';

void main() {
  test('reads the cells trimmed, and leaves out the empty rows', () {
    final table = CsvTable.parse(
      'Bonjour , Hello\r\n\r\n,\r\nMerci,Thank you',
      CsvSeparator.comma,
    );

    expect(table.rows, [
      ['Bonjour', 'Hello'],
      ['Merci', 'Thank you'],
    ]);
  });

  test('a quoted cell keeps its separators, quotes and line breaks', () {
    final table = CsvTable.parse(
      '"Paris, France","He said ""hello"""\n"two\nlines",5" pipe',
      CsvSeparator.comma,
    );

    expect(table.rows, [
      ['Paris, France', 'He said "hello"'],
      ['two\nlines', '5" pipe'],
    ]);
  });

  test('counts the columns of the longest row', () {
    final table = CsvTable.parse('a,b\nc,d,e\nf', CsvSeparator.comma);

    expect(table.columnCount, 3);
  });

  group('the separator', () {
    const files = {
      CsvSeparator.comma: 'Capital of France?,Paris,London\nHow many?,2,3',
      CsvSeparator.semicolon: 'one, two, three;un\nyes, sir;oui\nno;non',
      CsvSeparator.tab: 'to be; to exist\têtre\nhouse, home\tmaison',
      CsvSeparator.verticalBar: 'a|b\nc|d',
    };
    for (final MapEntry(key: separator, value: text) in files.entries) {
      test('is found in a file split by a ${separator.name}', () {
        expect(CsvTable.separatorOf(text), separator);
      });
    }

    test('is found around quoted cells that hold another one', () {
      expect(
        CsvTable.separatorOf('"a;b","c;d"\n"e;f","g;h"'),
        CsvSeparator.comma,
      );
    });

    test('is not the comma when another one splits as many rows', () {
      expect(
        CsvTable.separatorOf('Paris, France;Seine\nRome, Italy;Tiber'),
        CsvSeparator.semicolon,
      );
    });

    test('is found when some rows have more columns than the others', () {
      expect(CsvTable.separatorOf('a,b\nc,d\ne,f,g,h\ni'), CsvSeparator.comma);
    });

    test('is null for a text without columns', () {
      expect(CsvTable.separatorOf('A note.\nAnother line.'), isNull);
      expect(CsvTable.separatorOf(''), isNull);
      expect(
        CsvTable.separatorOf('{\n  "a": 1, "b": 2,\n  "c": {\n  }\n}'),
        isNull,
      );
    });
  });
}
