import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'backup_files.dart';
import 'file_too_large_exception.dart';

/// The system file dialogs, through the file_picker plugin.
class FilePickerBackupFiles implements BackupFiles {
  const FilePickerBackupFiles();

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    final saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/zip',
    );
    return saved != null;
  }

  /// With [maxBytes], reading stops as soon as the file goes past it and a
  /// [FileTooLargeException] is thrown, whatever size the picker reported.
  @override
  Future<Uint8List?> pick({int? maxBytes}) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    if (file == null || maxBytes == null) {
      return file?.readAsBytes();
    }
    final content = BytesBuilder(copy: false);
    await for (final chunk in file.readAsByteStream()) {
      content.add(chunk);
      if (content.length > maxBytes) {
        throw FileTooLargeException(maxBytes);
      }
    }
    return content.takeBytes();
  }
}
