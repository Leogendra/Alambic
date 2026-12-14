import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../data/group_file/group_file_archive.dart';
import '../../data/group_file/group_files.dart';
import '../../data/group_file/platform_group_files.dart';
import '../../data/images/image_downscaler.dart';
import '../cards/card_providers.dart';
import 'group_file_service.dart';
import 'group_providers.dart';

/// The file dialogs and the share sheet of the platform; replaced in tests.
final groupFilesProvider = Provider<GroupFiles>(
  (ref) => const PlatformGroupFiles(),
);

final groupFileServiceProvider = Provider(
  (ref) => GroupFileService(
    groups: ref.watch(groupServiceProvider),
    groupRepository: ref.watch(groupRepositoryProvider),
    cardRepository: ref.watch(cardRepositoryProvider),
    cards: ref.watch(cardServiceProvider),
    images: ref.watch(imageStoreProvider),
    archive: const GroupFileArchive(),
    downscaler: const ImageDownscaler(),
    files: ref.watch(groupFilesProvider),
  ),
);
