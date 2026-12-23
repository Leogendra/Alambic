import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:alambic/data/group_file/group_files.dart';
import 'package:alambic/data/group_file/picked_group_file.dart';

/// The dialogs and the share sheet in memory: what the user saves or shares
/// is what they pick next.
class FakeGroupFiles implements GroupFiles {
  String? savedName;
  Uint8List? saved;
  String? sharedName;
  Uint8List? shared;

  /// The content of the file the next [pick] returns; `null` simulates a
  /// cancelled dialog.
  Uint8List? picked;

  /// The name of that file.
  String pickedName = 'picked';

  /// The temporary folder of the last picked file.
  Directory? pickedFolder;

  /// Makes [save] behave as if the user cancelled.
  bool cancelSave = false;

  /// Makes [pick] fail with it, as a picker that refuses the file would.
  Exception? pickFailure;

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    if (cancelSave) {
      return false;
    }
    savedName = fileName;
    saved = bytes;
    return true;
  }

  @override
  Future<PickedGroupFile?> pick() async {
    final failure = pickFailure;
    final bytes = picked;
    if (failure != null) {
      throw failure;
    } else if (bytes == null) {
      return null;
    } else {
      final folder = Directory.systemTemp.createTempSync('alambic_import_');
      pickedFolder = folder;
      final file = File(p.join(folder.path, 'picked'))..writeAsBytesSync(bytes);
      return (file: file, name: pickedName);
    }
  }

  @override
  Future<void> share(String fileName, Uint8List bytes) async {
    sharedName = fileName;
    shared = bytes;
  }
}
