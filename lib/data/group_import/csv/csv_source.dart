import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../../group_file/invalid_group_file_exception.dart';
import '../../group_file/invalid_group_file_kind.dart';
import '../../images/image_store.dart';
import '../import_source.dart';
import '../imported_group.dart';
import 'csv_layout.dart';
import 'csv_separator.dart';
import 'csv_table.dart';
import 'csv_text.dart';

/// The single group of a CSV file, held in memory. Nothing in the file says
/// which columns are the faces of the cards: [groups] follows [layout], a first
/// guess that the user can correct, as they can the separator with [tableWith].
class CsvSource implements ImportSource {
  const CsvSource._({
    required this.name,
    required this.separator,
    required this.table,
    required this.layout,
    required this._text,
  });

  /// A text only: far above what a list of cards takes.
  static const int maxFileBytes = 10 * 1024 * 1024;

  /// Enough to tell a text from another file.
  static const int _headLength = 4096;

  static bool isCsv(File file) {
    final input = file.openSync();
    try {
      return CsvText.isText(input.readSync(_headLength));
    } finally {
      input.closeSync();
    }
  }

  /// Reads [file], which the user knows as [fileName]. The work runs in
  /// another isolate, so that the screen keeps moving.
  ///
  /// Throws an [InvalidGroupFileException] for a file that is too large, or
  /// whose text has no columns.
  static Future<CsvSource> open(File file, {required String fileName}) async {
    if (await file.length() > maxFileBytes) {
      throw const InvalidGroupFileException(
        InvalidGroupFileKind.tooLarge,
        'the CSV file is over $maxFileBytes bytes',
      );
    }
    return Isolate.run(() => _read(file, fileName));
  }

  static CsvSource _read(File file, String fileName) {
    final text = CsvText.decode(file.readAsBytesSync());
    final separator = CsvTable.separatorOf(text);
    if (separator == null) {
      throw const InvalidGroupFileException(
        InvalidGroupFileKind.notAGroupFile,
        'a text without columns',
      );
    }
    final name = p.basenameWithoutExtension(fileName).trim();
    return CsvSource._(
      name: name.isEmpty ? 'CSV' : name,
      separator: separator,
      table: CsvTable.parse(text, separator),
      layout: CsvLayout(hasTitles: _hasTitles(fileName)),
      text: text,
    );
  }

  /// A spreadsheet or an app that writes a `.csv` file usually names its
  /// columns; a `.txt` file is rather a list of cards typed by hand.
  static bool _hasTitles(String fileName) =>
      p.extension(fileName).toLowerCase() == '.csv';

  final String _text;

  /// The name of the file, without its extension.
  final String name;

  /// The one the file seems to use.
  final CsvSeparator separator;

  /// The rows read with [separator].
  final CsvTable table;

  /// The first two columns, under titles for a file named `.csv`.
  final CsvLayout layout;

  CsvTable tableWith(CsvSeparator separator) =>
      separator == this.separator ? table : CsvTable.parse(_text, separator);

  @override
  List<ImportedGroup> get groups => [layout.groupOf(table, name: name)];

  @override
  Future<void> prepareImages(Set<String> names) async {}

  @override
  Future<String?> storeImage(String name, ImageStore store) async => null;

  @override
  Future<void> close() async {}
}
