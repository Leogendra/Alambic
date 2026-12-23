import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../backup/file_picker_backup_files.dart';
import 'group_files.dart';
import 'invalid_group_file_exception.dart';
import 'invalid_group_file_kind.dart';
import 'picked_group_file.dart';

/// The system dialogs, through the file_picker and share_plus plugins.
class PlatformGroupFiles implements GroupFiles {
  const PlatformGroupFiles();

  static const _dialogs = FilePickerBackupFiles();

  /// An Anki collection with its images and its sounds is often over 100 MB.
  /// It stays on the disk: this cap only keeps the phone from being filled.
  static const int maxPickedBytes = 1024 * 1024 * 1024;

  @override
  Future<bool> save(String fileName, Uint8List bytes) =>
      _dialogs.save(fileName, bytes);

  /// Every file is offered: Android knows no type for the Anki ones, so a
  /// filter would grey them out.
  @override
  Future<PickedGroupFile?> pick() async {
    final picked = await FilePicker.pickFile();
    if (picked == null) {
      return null;
    }
    final folder = await _emptyFolder();
    try {
      final copy = File(p.join(folder.path, 'picked'));
      await _copy(picked.readAsByteStream(), copy);
      return (file: copy, name: picked.name);
    } on Object {
      await folder.delete(recursive: true);
      rethrow;
    } finally {
      // The plugin keeps a copy of its own.
      await FilePicker.clearTemporaryFiles();
    }
  }

  /// The same folder every time, so that an import cut short by the system
  /// leaves nothing for longer than the next one.
  Future<Directory> _emptyFolder() async {
    final folder = Directory(
      p.join((await getTemporaryDirectory()).path, 'group_import'),
    );
    if (await folder.exists()) {
      await folder.delete(recursive: true);
    }
    return folder.create(recursive: true);
  }

  Future<void> _copy(Stream<List<int>> content, File target) async {
    final output = target.openWrite();
    try {
      var length = 0;
      await for (final chunk in content) {
        length += chunk.length;
        if (length > maxPickedBytes) {
          throw const InvalidGroupFileException(
            InvalidGroupFileKind.tooLarge,
            'the file is over $maxPickedBytes bytes',
          );
        }
        output.add(chunk);
      }
    } finally {
      await output.close();
    }
  }

  @override
  Future<void> share(String fileName, Uint8List bytes) =>
      SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/zip')],
          fileNameOverrides: [fileName],
        ),
      );
}
