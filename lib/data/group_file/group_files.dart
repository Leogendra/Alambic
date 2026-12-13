import 'dart:typed_data';

import '../backup/backup_files.dart';

/// Where a group file goes and comes from: saved or picked like a backup,
/// and handed to another app through the share sheet. The platform is behind
/// this interface so that the logic is tested without it.
abstract interface class GroupFiles implements BackupFiles {
  /// Opens the share sheet with [bytes] as the file [fileName].
  Future<void> share(String fileName, Uint8List bytes);
}
