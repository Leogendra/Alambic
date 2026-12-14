import 'dart:io';

import 'package:alambic/data/ready_groups/ready_group_catalog.dart';

/// The catalog of the ready-group themes, read from its asset file.
final ReadyGroupCatalog testReadyGroupCatalog = ReadyGroupCatalog.parse(
  File(ReadyGroupCatalog.asset).readAsStringSync(),
);
