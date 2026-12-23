import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import '../../../domain/anki/anki_note_converter.dart';
import '../../../domain/anki/anki_note_type.dart';
import '../../group_file/group_file.dart';
import '../../group_file/invalid_group_file_exception.dart';
import '../../group_file/invalid_group_file_kind.dart';
import '../../images/image_downscaler.dart';
import '../../images/image_store.dart';
import '../import_source.dart';
import '../imported_group.dart';
import 'anki_archive.dart';
import 'anki_collection.dart';
import 'anki_limits.dart';

/// The decks of an Anki package (`.apkg`, or `.colpkg` for a whole
/// collection), each one a group. The file stays on the disk: only the texts
/// are in memory, and the images are read once the decks are chosen.
class AnkiPackage implements ImportSource {
  AnkiPackage._(this._file, this._downscaler, this._limits, this.groups);

  /// Reads [file], which sits alone in a temporary folder. The work runs in
  /// another isolate, so that the screen keeps moving.
  ///
  /// Throws an [InvalidGroupFileException] for a package that is damaged, too
  /// large, in another layout than the current one of Anki, or without a card
  /// to import.
  static Future<AnkiPackage> open(
    File file,
    ImageDownscaler downscaler, {
    AnkiLimits limits = const AnkiLimits(),
  }) async {
    final groups = await Isolate.run(() => _readGroups(file, limits));
    return AnkiPackage._(file, downscaler, limits, groups);
  }

  final File _file;
  final ImageDownscaler _downscaler;
  final AnkiLimits _limits;

  /// The decks that have cards, by name. One whose cards are all skipped is
  /// among them, without any card.
  @override
  final List<ImportedGroup> groups;

  /// The scaled down copy of each prepared image, by its name in the package.
  Map<String, String> _preparedImages = const {};

  /// Each image is prepared once, however many cards show it.
  @override
  Future<void> prepareImages(Set<String> names) async {
    if (names.isEmpty) {
      return;
    }
    final file = _file;
    final downscaler = _downscaler;
    final limits = _limits;
    _preparedImages = await Isolate.run(
      () => _extractImages(file, limits, names, downscaler),
    );
  }

  @override
  Future<String?> storeImage(String name, ImageStore store) async {
    final path = _preparedImages[name];
    return path == null ? null : store.add(path);
  }

  @override
  Future<void> close() async {
    final folder = _file.parent;
    if (await folder.exists()) {
      await folder.delete(recursive: true);
    }
  }

  static T _withArchive<T>(
    File file,
    AnkiLimits limits,
    T Function(AnkiArchive archive) read,
  ) {
    final input = InputFileStream(file.path);
    try {
      return read(AnkiArchive(ZipDecoder().decodeStream(input), limits));
    } finally {
      input.closeSync();
    }
  }

  static List<ImportedGroup> _readGroups(File file, AnkiLimits limits) {
    final List<ImportedGroup> groups;
    try {
      groups = _withArchive(file, limits, (archive) {
        final target = File(p.join(file.parent.path, 'collection.db'));
        archive.extractCollection(target);
        final collection = AnkiCollection.open(target);
        try {
          return _convert(collection, hasImage: archive.hasImage);
        } finally {
          collection.close();
          target.deleteSync();
        }
      });
    } on InvalidGroupFileException {
      rethrow;
    } on FileSystemException {
      // The phone is out of space: the package is not at fault.
      rethrow;
    } on Object catch (error) {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.corrupted,
        'the Anki package cannot be read: $error',
      );
    }
    if (groups.every((group) => group.cards.isEmpty)) {
      throw const InvalidGroupFileException(
        InvalidGroupFileKind.noCard,
        'no card to import in the Anki package',
      );
    }
    return groups;
  }

  static List<ImportedGroup> _convert(
    AnkiCollection collection, {
    required bool Function(String name) hasImage,
  }) {
    final decks = collection.readDecks();
    final noteTypes = collection.readNoteTypes();
    final converter = AnkiNoteConverter(hasImage: hasImage);
    final cards = <int, List<GroupFileCard>>{};
    final skippedCards = <int, int>{};
    for (final note in collection.readNotes()) {
      final converted = converter.convert(
        noteTypes[note.noteTypeId] ?? _unknownType,
        note.fields,
        note.ordinals,
      );
      (cards[note.deckId] ??= []).addAll([
        for (final (:front, :back) in converted.cards)
          GroupFileCard(
            frontText: front.text,
            frontImage: front.image,
            backText: back.text,
            backImage: back.image,
          ),
      ]);
      skippedCards.update(
        note.deckId,
        (count) => count + converted.skippedCards,
        ifAbsent: () => converted.skippedCards,
      );
    }
    return [
      for (final MapEntry(key: deckId, value: cards) in cards.entries)
        ImportedGroup(
          name: _nameOf(decks[deckId] ?? const []),
          cards: cards,
          skippedCards: skippedCards[deckId]!,
        ),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  /// A note whose type is missing has no template: its cards are skipped.
  static const AnkiNoteType _unknownType = AnkiNoteType(
    isCloze: false,
    fieldNames: [],
    templates: [],
  );

  /// "Lang / Spanish / Verbs": groups are not nested.
  static String _nameOf(List<String> levels) {
    final name = [
      for (final level in levels)
        if (level.trim().isNotEmpty) level.trim(),
    ].join(' / ');
    return name.isEmpty ? 'Anki' : name;
  }

  /// Writes a scaled down copy of the images [names] next to [file], one at a
  /// time, and returns their paths. An image that cannot be read is left out:
  /// a deck is worth importing without it.
  static Map<String, String> _extractImages(
    File file,
    AnkiLimits limits,
    Set<String> names,
    ImageDownscaler downscaler,
  ) => _withArchive(file, limits, (archive) {
    final paths = <String, String>{};
    for (final (index, name) in names.indexed) {
      try {
        final bytes = downscaler.downscaleSync(archive.readImage(name));
        // Named by rank: nothing of a name from the file reaches the disk.
        final path = p.join(
          file.parent.path,
          'image$index${ImageDownscaler.extensionOf(bytes)}',
        );
        File(path).writeAsBytesSync(bytes);
        paths[name] = path;
      } on FileSystemException {
        rethrow;
      } on Object {
        continue;
      }
    }
    return paths;
  });
}
