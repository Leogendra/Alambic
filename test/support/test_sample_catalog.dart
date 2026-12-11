import 'dart:io';

import 'package:alambic/data/samples/sample_catalog.dart';

/// The catalog of the sample themes, read from its asset file.
final SampleCatalog testSampleCatalog = SampleCatalog.parse(
  File(SampleCatalog.asset).readAsStringSync(),
);
