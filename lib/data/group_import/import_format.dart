import 'dart:io';

import 'package:archive/archive_io.dart';

import '../group_file/group_file_archive.dart';
import 'anki/anki_archive.dart';
import 'csv/csv_source.dart';

/// What a file to import is, told by its content: the name of a file proves
/// nothing, and Android knows no type for the Anki ones.
enum ImportFormat {
  /// A group exported by Alambic.
  groupFile,

  /// A deck or a whole collection exported by Anki or a compatible app.
  ankiPackage,

  /// A text, which may be a table.
  csv,

  unknown;

  static ImportFormat of(File file) {
    if (CsvSource.isCsv(file)) {
      return csv;
    }
    final input = InputFileStream(file.path);
    try {
      final archive = ZipDecoder().decodeStream(input);
      if (archive.findFile(GroupFileArchive.manifestName) != null) {
        return groupFile;
      } else if (AnkiArchive.isAnki(archive)) {
        return ankiPackage;
      } else {
        return unknown;
      }
    } on ArchiveException {
      return unknown;
    } finally {
      input.closeSync();
    }
  }
}
