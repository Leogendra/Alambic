import 'package:alambic/application/groups/group_file_service.dart';
import 'package:alambic/application/groups/group_import_service.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/group_file/group_file_archive.dart';
import 'package:alambic/data/group_import/import_source_reader.dart';
import 'package:alambic/data/images/image_downscaler.dart';
import 'package:alambic/data/images/image_store.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/domain/cards/flashcard.dart';

import 'fake_group_files.dart';
import 'fixed_clock.dart';
import 'sample_data.dart';
import 'test_database.dart';
import 'test_images.dart';

/// A device: its database, its images, and the services that export a group
/// from it and import groups into it.
class ImportDevice {
  ImportDevice(
    FakeGroupFiles files, {
    GroupFileArchive archive = const GroupFileArchive(),
    ImageDownscaler downscaler = const ImageDownscaler(),
  }) : database = openTestDatabase(),
       images = openTestImageStore() {
    services = SampleServices(database, FixedClock(sampleNow), images: images);
    groupFiles = GroupFileService(
      groupRepository: GroupRepository(database),
      cardRepository: CardRepository(database),
      images: images,
      archive: archive,
      files: files,
    );
    imports = GroupImportService(
      groups: services.groups,
      cardRepository: CardRepository(database),
      cards: services.cards,
      images: images,
      reader: ImportSourceReader(archive: archive, downscaler: downscaler),
      files: files,
    );
  }

  final AlambicDatabase database;
  final ImageStore images;
  late final SampleServices services;
  late final GroupFileService groupFiles;
  late final GroupImportService imports;

  /// The names of the groups, in alphabetical order.
  Future<List<String>> groupNames() async => [
    for (final group in await GroupRepository(database).watchAll().first)
      group.name,
  ];

  Future<List<Flashcard>> cards(int groupId) =>
      CardRepository(database).getCardsOfGroup(groupId);

  Future<List<String>> fronts(int groupId) async => [
    for (final card in await cards(groupId)) card.frontText ?? '',
  ];
}
