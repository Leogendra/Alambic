import 'dart:io';
import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

import '../../../domain/anki/anki_card_template.dart';
import '../../../domain/anki/anki_note_type.dart';
import 'anki_note.dart';
import 'protobuf_message.dart';

/// The SQLite collection of an Anki package.
class AnkiCollection {
  AnkiCollection.open(File file)
    : _database = sqlite3.open(file.path, mode: OpenMode.readWrite) {
    _database
      // Anki sorts names with a collation of its own. SQLite refuses to read
      // some tables without it, even in another order.
      ..createCollation(
        name: 'unicase',
        function: (a, b) =>
            (a ?? '').toLowerCase().compareTo((b ?? '').toLowerCase()),
      )
      ..execute('PRAGMA trusted_schema = OFF');
  }

  final Database _database;

  /// The names of a deck and of the ones that hold it, from the outermost, by
  /// id of the deck.
  Map<int, List<String>> readDecks() => {
    for (final row in _database.select('SELECT id, name FROM decks'))
      row['id'] as int: (row['name'] as String).split('\x1f'),
  };

  Map<int, AnkiNoteType> readNoteTypes() {
    final fieldNames = <int, List<String>>{};
    for (final row in _database.select(
      'SELECT ntid, name FROM fields ORDER BY ntid, ord',
    )) {
      (fieldNames[row['ntid'] as int] ??= []).add(row['name'] as String);
    }
    final templates = <int, List<AnkiCardTemplate>>{};
    for (final row in _database.select(
      'SELECT ntid, config FROM templates ORDER BY ntid, ord',
    )) {
      final config = ProtobufMessage.decode(row['config'] as Uint8List);
      (templates[row['ntid'] as int] ??= []).add(
        AnkiCardTemplate(front: config.text(1), back: config.text(2)),
      );
    }
    return {
      for (final row in _database.select('SELECT id, config FROM notetypes'))
        row['id'] as int: AnkiNoteType(
          isCloze:
              ProtobufMessage.decode(row['config'] as Uint8List).integer(1) ==
              _clozeKind,
          fieldNames: fieldNames[row['id']] ?? const [],
          templates: templates[row['id']] ?? const [],
        ),
    };
  }

  static const int _clozeKind = 1;

  /// The notes in the order they were written, once per deck that has cards of
  /// theirs. A card studied through a filtered deck counts in its own deck.
  Iterable<AnkiNote> readNotes() sync* {
    final statement = _database.prepare(
      'SELECT notes.id, notes.mid, notes.flds, cards.ord, '
      'CASE cards.odid WHEN 0 THEN cards.did ELSE cards.odid END AS deck '
      'FROM cards JOIN notes ON notes.id = cards.nid '
      'ORDER BY notes.id, deck, cards.ord',
    );
    try {
      final rows = statement.selectCursor();
      int? noteId;
      AnkiNote? note;
      while (rows.moveNext()) {
        final row = rows.current;
        final deckId = row['deck'] as int;
        if (note == null || row['id'] != noteId || deckId != note.deckId) {
          if (note != null) {
            yield note;
          }
          noteId = row['id'] as int;
          note = AnkiNote(
            noteTypeId: row['mid'] as int,
            deckId: deckId,
            fields: (row['flds'] as String).split('\x1f'),
            ordinals: [],
          );
        }
        note.ordinals.add(row['ord'] as int);
      }
      if (note != null) {
        yield note;
      }
    } finally {
      statement.close();
    }
  }

  void close() => _database.close();
}
