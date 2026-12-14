import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'group_file.dart';
import 'invalid_group_file_exception.dart';
import 'invalid_group_file_kind.dart';

/// Reads and writes the zip file of a group: one JSON document with its name
/// and its cards in order, and the card images in an `images/` folder.
///
/// Every failure to read is an [InvalidGroupFileException], so that the
/// caller refuses a bad file before creating anything.
///
/// The whole file is read into memory, so two caps keep a zip bomb out: one
/// on the zip file, one on the size of its entries once inflated.
class GroupFileArchive {
  const GroupFileArchive({
    this.maxFileBytes = defaultMaxFileBytes,
    this.maxContentBytes = defaultMaxContentBytes,
  });

  /// The zip file as picked: 50 MB.
  static const int defaultMaxFileBytes = 50 * 1024 * 1024;

  /// The entries added up, once inflated: 100 MB.
  static const int defaultMaxContentBytes = 100 * 1024 * 1024;

  final int maxFileBytes;
  final int maxContentBytes;

  static const String manifestName = 'group.json';
  static const String imagesFolder = 'images/';
  static const String formatName = 'alambic-group';

  /// Layout of the zip file. Raised when the structure of the file changes.
  static const int formatVersion = 1;

  Uint8List encode(GroupFile group) {
    final manifest = jsonEncode({
      'format': formatName,
      'formatVersion': formatVersion,
      'name': group.name,
      'cards': [
        for (final card in group.cards)
          {
            'front': card.frontText,
            'frontImage': card.frontImage,
            'back': card.backText,
            'backImage': card.backImage,
          },
      ],
    });
    final archive = Archive()
      ..addFile(ArchiveFile.bytes(manifestName, utf8.encode(manifest)));
    for (final MapEntry(key: name, value: bytes) in group.images.entries) {
      archive.addFile(ArchiveFile.bytes('$imagesFolder$name', bytes));
    }
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  GroupFile decode(Uint8List bytes) {
    if (bytes.length > maxFileBytes) {
      throw _tooLarge('the zip file is over $maxFileBytes bytes');
    }
    final archive = _openArchive(bytes);
    _checkContentSize(archive);
    final manifest = _readManifest(archive);
    final images = _readImages(archive);
    return GroupFile(
      name: _readName(manifest),
      cards: _readCards(manifest, images),
      images: images,
    );
  }

  Archive _openArchive(Uint8List bytes) {
    try {
      return ZipDecoder().decodeBytes(bytes);
    } on Object {
      throw const InvalidGroupFileException(
        InvalidGroupFileKind.notAGroupFile,
        'not a zip file',
      );
    }
  }

  /// The size an entry declares is checked before any entry is read, and the
  /// decoder does not inflate an entry past the size it declares, so what is
  /// read never goes over the cap.
  void _checkContentSize(Archive archive) {
    var total = 0;
    for (final file in archive.files.where((file) => file.isFile)) {
      if (file.size < 0) {
        throw InvalidGroupFileException(
          InvalidGroupFileKind.corrupted,
          '${file.name} declares a negative size',
        );
      }
      total += file.size;
      if (total > maxContentBytes) {
        throw _tooLarge('the content is over $maxContentBytes bytes');
      }
    }
  }

  Map<String, Object?> _readManifest(Archive archive) {
    final file = archive.findFile(manifestName);
    if (file == null) {
      throw const InvalidGroupFileException(
        InvalidGroupFileKind.notAGroupFile,
        'no $manifestName in the zip file',
      );
    }
    final Object? manifest;
    try {
      manifest = jsonDecode(utf8.decode(_read(file)));
    } on FormatException {
      throw const InvalidGroupFileException(
        InvalidGroupFileKind.corrupted,
        '$manifestName is not valid JSON',
      );
    }
    if (manifest is! Map<String, Object?> || manifest['format'] != formatName) {
      throw const InvalidGroupFileException(
        InvalidGroupFileKind.notAGroupFile,
        '$manifestName is not an Alambic group',
      );
    }
    final version = manifest['formatVersion'];
    if (version is! int || version > formatVersion) {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.incompatibleVersion,
        'group format $version, this app reads up to $formatVersion',
      );
    }
    return manifest;
  }

  String _readName(Map<String, Object?> manifest) {
    final name = manifest['name'];
    if (name is! String || name.trim().isEmpty) {
      throw const InvalidGroupFileException(
        InvalidGroupFileKind.corrupted,
        'no group name',
      );
    }
    return name.trim();
  }

  List<GroupFileCard> _readCards(
    Map<String, Object?> manifest,
    Map<String, Uint8List> images,
  ) {
    final cards = manifest['cards'];
    if (cards is! List<Object?>) {
      throw const InvalidGroupFileException(
        InvalidGroupFileKind.corrupted,
        'no cards',
      );
    }
    return [
      for (final (index, card) in cards.indexed) _readCard(index, card, images),
    ];
  }

  GroupFileCard _readCard(
    int index,
    Object? card,
    Map<String, Uint8List> images,
  ) {
    if (card is! Map<String, Object?>) {
      throw _malformed(index);
    }
    final frontText = _optionalString(index, card['front']);
    final backText = _optionalString(index, card['back']);
    final frontImage = _optionalString(index, card['frontImage']);
    final backImage = _optionalString(index, card['backImage']);
    for (final image in [?frontImage, ?backImage]) {
      if (!images.containsKey(image)) {
        throw InvalidGroupFileException(
          InvalidGroupFileKind.corrupted,
          'card ${index + 1} refers to the missing image $image',
        );
      }
    }
    if (!_hasContent(frontText, frontImage) ||
        !_hasContent(backText, backImage)) {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.corrupted,
        'card ${index + 1} has an empty face',
      );
    }
    return GroupFileCard(
      frontText: frontText,
      frontImage: frontImage,
      backText: backText,
      backImage: backImage,
    );
  }

  String? _optionalString(int index, Object? value) {
    if (value == null || value is String) {
      return value as String?;
    }
    throw _malformed(index);
  }

  bool _hasContent(String? text, String? image) =>
      image != null || (text != null && text.trim().isNotEmpty);

  InvalidGroupFileException _malformed(int index) => InvalidGroupFileException(
    InvalidGroupFileKind.corrupted,
    'card ${index + 1} is malformed',
  );

  Map<String, Uint8List> _readImages(Archive archive) => {
    for (final file in archive.files)
      if (file.isFile && file.name.startsWith(imagesFolder))
        _imageName(file.name): _read(file),
  };

  Uint8List _read(ArchiveFile file) {
    try {
      return file.readBytes()!;
    } on Object {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.corrupted,
        '${file.name} cannot be inflated',
      );
    }
  }

  InvalidGroupFileException _tooLarge(String detail) =>
      InvalidGroupFileException(InvalidGroupFileKind.tooLarge, detail);

  /// An image sits directly in the folder, so that no name is a path.
  String _imageName(String entryName) {
    final name = entryName.substring(imagesFolder.length);
    if (name.isEmpty || name.contains('/') || name.contains(r'\')) {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.corrupted,
        'unexpected image path $entryName',
      );
    }
    return name;
  }
}
