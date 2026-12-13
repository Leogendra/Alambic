import 'dart:typed_data';

import 'package:alambic/data/group_file/group_files.dart';

import 'fake_backup_files.dart';

/// The dialogs and the share sheet in memory: what the user saves or shares
/// is what they pick next.
class FakeGroupFiles extends FakeBackupFiles implements GroupFiles {
  FakeGroupFiles({super.picked});

  String? sharedName;
  Uint8List? shared;

  @override
  Future<void> share(String fileName, Uint8List bytes) async {
    sharedName = fileName;
    shared = bytes;
  }
}
