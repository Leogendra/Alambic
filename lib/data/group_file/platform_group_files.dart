import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import '../backup/file_picker_backup_files.dart';
import '../backup/file_too_large_exception.dart';
import 'group_file_archive.dart';
import 'group_files.dart';
import 'invalid_group_file_exception.dart';
import 'invalid_group_file_kind.dart';

/// The system dialogs, through the file_picker and share_plus plugins.
class PlatformGroupFiles implements GroupFiles {
  const PlatformGroupFiles();

  static const _dialogs = FilePickerBackupFiles();

  @override
  Future<bool> save(String fileName, Uint8List bytes) =>
      _dialogs.save(fileName, bytes);

  @override
  Future<Uint8List?> pick() async {
    try {
      return await _dialogs.pick(
        maxBytes: GroupFileArchive.defaultMaxFileBytes,
      );
    } on FileTooLargeException catch (error) {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.tooLarge,
        'the zip file is over ${error.maxBytes} bytes',
      );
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
