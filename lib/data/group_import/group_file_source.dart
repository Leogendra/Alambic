import '../group_file/group_file.dart';
import '../images/image_downscaler.dart';
import '../images/image_store.dart';
import 'import_source.dart';
import 'imported_group.dart';

/// The single group of an Alambic group file, held in memory with its images.
class GroupFileSource implements ImportSource {
  const GroupFileSource(this._file);

  final GroupFile _file;

  @override
  List<ImportedGroup> get groups => [
    ImportedGroup(name: _file.name, cards: _file.cards),
  ];

  @override
  Future<void> prepareImages(Set<String> names) async {}

  /// The extension is the one of the format of the image, which scaling it
  /// down may have changed.
  @override
  Future<String?> storeImage(String name, ImageStore store) {
    final bytes = _file.images[name]!;
    return store.addBytes(bytes, extension: ImageDownscaler.extensionOf(bytes));
  }

  @override
  Future<void> close() async {}
}
