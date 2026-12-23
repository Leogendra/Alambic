import 'dart:typed_data';

import 'package:alambic/data/group_import/import_source.dart';
import 'package:alambic/data/group_import/imported_group.dart';
import 'package:alambic/data/images/image_store.dart';

/// A file already read, made of [groups]: each image their cards name is
/// stored as one byte.
class FakeImportSource implements ImportSource {
  FakeImportSource(this.groups);

  @override
  final List<ImportedGroup> groups;

  @override
  Future<void> prepareImages(Set<String> names) async {}

  @override
  Future<String?> storeImage(String name, ImageStore store) =>
      store.addBytes(Uint8List.fromList([1]));

  @override
  Future<void> close() async {}
}
