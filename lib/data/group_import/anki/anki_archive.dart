import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import '../../group_file/invalid_group_file_exception.dart';
import '../../group_file/invalid_group_file_kind.dart';
import 'anki_limits.dart';
import 'protobuf_message.dart';

/// The zip file of an Anki package: a SQLite collection, the list of the media
/// files, and these files, named by their rank in the list. The collection,
/// the list and each media file are compressed with zstd.
class AnkiArchive {
  /// Throws an [InvalidGroupFileException] for any layout but the current one
  /// of Anki, earlier or later.
  factory AnkiArchive(Archive archive, AnkiLimits limits) {
    final meta = archive.findFile(_metaName);
    final version = meta == null
        ? 0
        : ProtobufMessage.decode(_read(meta)).integer(1);
    if (version != _layoutVersion) {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.incompatibleVersion,
        'Anki package $version, this app reads $_layoutVersion',
      );
    }
    final collection = archive.findFile(_collectionName);
    if (collection == null) {
      throw const InvalidGroupFileException(
        InvalidGroupFileKind.corrupted,
        'no collection in the Anki package',
      );
    }
    return AnkiArchive._(archive, collection, limits);
  }

  AnkiArchive._(this._archive, this._collection, this._limits);

  static const String _metaName = 'meta';
  static const String _mediaListName = 'media';
  static const int _layoutVersion = 3;
  static const String _collectionName = 'collection.anki21b';

  /// In the packages of every layout. In the current one, it only holds a card
  /// that asks the user of an older app to update.
  static const String _oldestCollectionName = 'collection.anki2';

  /// The formats that a card can show.
  static const Set<String> _imageExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.gif',
    '.webp',
    '.bmp',
  };

  /// Whether [archive] is an Anki package, of any layout: one that cannot be
  /// read is refused as such, and not as an unknown file.
  static bool isAnki(Archive archive) =>
      archive.findFile(_collectionName) != null ||
      archive.findFile(_oldestCollectionName) != null;

  final Archive _archive;
  final ArchiveFile _collection;
  final AnkiLimits _limits;

  /// Writes the SQLite collection to [target].
  void extractCollection(File target) {
    _checkSize(_collection, _limits.collectionBytes);
    final output = OutputFileStream(target.path);
    try {
      ZstdDecoder().decodeStream(
        _collection.getContent()!,
        output,
        throwOnError: true,
        maxOutputSize: _limits.collectionBytes,
      );
      _collection.clear();
    } on ArchiveLimitException {
      throw _tooLarge(_collection);
    } finally {
      output.closeSync();
    }
  }

  /// The entry of each image of the package, by the name the cards give it.
  late final Map<String, ArchiveFile> _images = {
    for (final MapEntry(key: name, value: entryName) in _readMediaList())
      if (_imageExtensions.contains(p.extension(name).toLowerCase()))
        name: ?_archive.findFile(entryName),
  };

  bool hasImage(String name) => _images.containsKey(name);

  /// The bytes of the image [name]. Throws when it is damaged or over the
  /// size that [AnkiLimits] allows.
  Uint8List readImage(String name) {
    final entry = _images[name]!;
    _checkSize(entry, _limits.imageBytes);
    try {
      return _inflate(entry, _limits.imageBytes);
    } finally {
      entry.clear();
    }
  }

  Iterable<MapEntry<String, String>> _readMediaList() {
    final list = _archive.findFile(_mediaListName);
    if (list == null) {
      return const [];
    }
    _checkSize(list, _limits.mediaListBytes);
    final entries = ProtobufMessage.decode(
      _inflate(list, _limits.mediaListBytes),
    ).messages(1);
    return [
      for (final (index, entry) in entries.indexed)
        MapEntry(entry.text(1), '$index'),
    ];
  }

  Uint8List _inflate(ArchiveFile entry, int maxBytes) {
    try {
      return ZstdDecoder().decodeBytes(
        _read(entry),
        throwOnError: true,
        maxOutputSize: maxBytes,
      );
    } on ArchiveLimitException {
      throw _tooLarge(entry);
    }
  }

  static Uint8List _read(ArchiveFile entry) => entry.readBytes()!;

  /// The size an entry declares is enough to check: the decoder does not
  /// inflate it past that size.
  static void _checkSize(ArchiveFile entry, int maxBytes) {
    if (entry.size > maxBytes) {
      throw _tooLarge(entry);
    }
  }

  static InvalidGroupFileException _tooLarge(ArchiveFile entry) =>
      InvalidGroupFileException(
        InvalidGroupFileKind.tooLarge,
        '${entry.name} is too large once inflated',
      );
}
