import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../group_file/group_file.dart';
import '../group_file/group_file_archive.dart';
import '../group_file/invalid_group_file_exception.dart';
import '../group_file/invalid_group_file_kind.dart';
import '../images/image_downscaler.dart';
import 'anki/anki_package.dart';
import 'group_file_source.dart';
import 'import_format.dart';
import 'import_source.dart';

/// Reads a file of any format that Alambic can import.
class ImportSourceReader {
  const ImportSourceReader({required this._archive, required this._downscaler});

  final GroupFileArchive _archive;
  final ImageDownscaler _downscaler;

  /// Reads and checks [file], which sits alone in a temporary folder. That
  /// folder is deleted once nothing needs it: here for an Alambic group or a
  /// refused file, else when the source is closed.
  ///
  /// Throws an [InvalidGroupFileException] for a file that cannot be
  /// imported.
  Future<ImportSource> read(File file) async {
    final folder = file.parent;
    ImportSource? source;
    try {
      switch (await Isolate.run(() => ImportFormat.of(file))) {
        case ImportFormat.ankiPackage:
          return source = await AnkiPackage.open(file, _downscaler);
        case ImportFormat.groupFile:
          return GroupFileSource(await _readGroup(file));
        case ImportFormat.unknown:
          throw const InvalidGroupFileException(
            InvalidGroupFileKind.notAGroupFile,
            'neither an Alambic group nor an Anki package',
          );
      }
    } finally {
      if (source == null) {
        await folder.delete(recursive: true);
      }
    }
  }

  /// The group with its images scaled down as the gallery picker does. An
  /// image that cannot be read refuses the file: Alambic wrote it, so the file
  /// is damaged.
  Future<GroupFile> _readGroup(File file) async {
    if (await file.length() > _archive.maxFileBytes) {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.tooLarge,
        'the zip file is over ${_archive.maxFileBytes} bytes',
      );
    }
    final group = _archive.decode(await file.readAsBytes());
    return GroupFile(
      name: group.name,
      cards: group.cards,
      images: {
        for (final MapEntry(key: name, value: image) in group.images.entries)
          name: await _downscale(name, image),
      },
    );
  }

  Future<Uint8List> _downscale(String name, Uint8List image) async {
    try {
      return await _downscaler.downscale(image);
    } on UnreadableImageException {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.corrupted,
        'the image $name cannot be read',
      );
    } on ImageTooLargeException catch (error) {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.tooLarge,
        'the image $name is ${error.width}x${error.height}',
      );
    }
  }
}
