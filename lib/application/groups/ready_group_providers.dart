import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/group_file/group_file.dart';
import '../../data/group_file/group_file_archive.dart';
import '../../data/ready_groups/ready_group_catalog.dart';
import '../../data/ready_groups/ready_group_edition.dart';
import 'group_file_providers.dart';
import 'group_providers.dart';
import 'ready_group_service.dart';

/// The ready-group themes. Always overridden: by the app entry point with the
/// catalog read before the first frame, by tests with the catalog file.
final readyGroupCatalogProvider = Provider<ReadyGroupCatalog>(
  (ref) =>
      throw UnimplementedError('readyGroupCatalogProvider must be overridden'),
);

final readyGroupServiceProvider = Provider(
  (ref) => ReadyGroupService(
    groups: ref.watch(groupServiceProvider),
    groupFiles: ref.watch(groupFileServiceProvider),
    archive: const GroupFileArchive(),
    loadPart: (theme, part, languageCode) => theme.load(part, languageCode),
  ),
);

/// A ready-to-use group in a language, shown before it is created. Dropped once
/// nothing shows it, since its images are kept in memory.
final readyGroupProvider = FutureProvider.autoDispose
    .family<GroupFile, ReadyGroupEdition>(
      (ref, edition) => ref.watch(readyGroupServiceProvider).load(edition),
    );
