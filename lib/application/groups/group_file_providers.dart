import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../data/group_file/group_file_archive.dart';
import '../../data/group_file/group_files.dart';
import '../../data/group_file/platform_group_files.dart';
import '../../data/group_import/import_source_reader.dart';
import '../../data/images/image_downscaler.dart';
import '../cards/card_providers.dart';
import 'group_file_service.dart';
import 'group_import_service.dart';
import 'group_providers.dart';

/// The file dialogs and the share sheet of the platform; replaced in tests.
final groupFilesProvider = Provider<GroupFiles>(
  (ref) => const PlatformGroupFiles(),
);

final groupFileServiceProvider = Provider(
  (ref) => GroupFileService(
    groupRepository: ref.watch(groupRepositoryProvider),
    cardRepository: ref.watch(cardRepositoryProvider),
    images: ref.watch(imageStoreProvider),
    archive: const GroupFileArchive(),
    files: ref.watch(groupFilesProvider),
  ),
);

final groupImportServiceProvider = Provider(
  (ref) => GroupImportService(
    groups: ref.watch(groupServiceProvider),
    cardRepository: ref.watch(cardRepositoryProvider),
    cards: ref.watch(cardServiceProvider),
    images: ref.watch(imageStoreProvider),
    reader: const ImportSourceReader(
      archive: GroupFileArchive(),
      downscaler: ImageDownscaler(),
    ),
    files: ref.watch(groupFilesProvider),
  ),
);
