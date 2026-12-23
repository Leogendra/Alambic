import '../images/image_store.dart';
import 'imported_group.dart';

/// A file read and checked, from which groups can be created: the groups it
/// offers, and the images their cards name.
abstract interface class ImportSource {
  List<ImportedGroup> get groups;

  /// Gets the images [names] ready to be stored.
  Future<void> prepareImages(Set<String> names);

  /// Copies the prepared image [name] into [store] and returns its new name
  /// there, or `null` when the image cannot be read.
  Future<String?> storeImage(String name, ImageStore store);

  /// Deletes what the file left on the disk. Nothing can be read afterwards.
  Future<void> close();
}
