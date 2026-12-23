import 'dart:typed_data';

import 'picked_group_file.dart';

/// Where a group file goes, and where a file to import comes from. The
/// platform is behind this interface so that the logic is tested without it.
abstract interface class GroupFiles {
  /// Lets the user choose where to save [bytes] as [fileName]. Returns
  /// `false` when they cancel.
  Future<bool> save(String fileName, Uint8List bytes);

  /// Opens the share sheet with [bytes] as the file [fileName].
  Future<void> share(String fileName, Uint8List bytes);

  /// Lets the user pick a file, whatever its type, and copies it alone in a
  /// temporary folder, which the caller deletes. Returns `null` when they
  /// cancel.
  Future<PickedGroupFile?> pick();
}
