import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/group_file/group_file.dart';
import '../../data/group_file/group_file_archive.dart';
import '../../data/samples/sample_catalog.dart';
import '../../data/samples/sample_edition.dart';
import 'group_file_providers.dart';
import 'group_providers.dart';
import 'sample_group_service.dart';

/// The sample themes. Always overridden: by the app entry point with the
/// catalog read before the first frame, by tests with the catalog file.
final sampleCatalogProvider = Provider<SampleCatalog>(
  (ref) => throw UnimplementedError('sampleCatalogProvider must be overridden'),
);

final sampleGroupServiceProvider = Provider(
  (ref) => SampleGroupService(
    groups: ref.watch(groupServiceProvider),
    groupFiles: ref.watch(groupFileServiceProvider),
    archive: const GroupFileArchive(),
    loadPart: (theme, part, languageCode) => theme.load(part, languageCode),
  ),
);

/// A sample group in a language, shown before it is created. Dropped once
/// nothing shows it, since its images are kept in memory.
final sampleGroupProvider = FutureProvider.autoDispose
    .family<GroupFile, SampleEdition>(
      (ref, edition) => ref.watch(sampleGroupServiceProvider).load(edition),
    );
