import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import '../backup/file_picker_backup_files.dart';
import 'group_files.dart';

/// The system dialogs, through the file_picker and share_plus plugins.
class PlatformGroupFiles implements GroupFiles {
  const PlatformGroupFiles();

  static const _dialogs = FilePickerBackupFiles();

  @override
  Future<bool> save(String fileName, Uint8List bytes) =>
      _dialogs.save(fileName, bytes);

  @override
  Future<Uint8List?> pick() => _dialogs.pick();

  @override
  Future<void> share(String fileName, Uint8List bytes) =>
      SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/zip')],
          fileNameOverrides: [fileName],
        ),
      );
}
