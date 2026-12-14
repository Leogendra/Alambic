import 'package:flutter/services.dart';

import 'localized_text.dart';
import 'sample_category.dart';
import 'sample_part.dart';
import 'sample_split.dart';

/// A theme of sample groups, the groups of example cards shipped with the
/// app. Its cards are in one file per part and language, in its [format]:
/// the parts of its [split], or the single [SamplePart.all] when it is not
/// split.
class SampleTheme {
  const SampleTheme({
    required this.id,
    required this.category,
    required this.split,
    required this.format,
    required this.isAlphabetical,
    required this.languageCodes,
    required this.names,
  });

  /// The name of its folder in `assets/samples/`.
  final String id;
  final SampleCategory category;

  /// `null` when its cards are not split.
  final SampleSplit? split;

  /// How the files of its cards are written.
  final SampleFormat format;

  /// Whether its cards are sorted by their front, whatever the order of the
  /// lines in the files. Otherwise they keep that order, part after part.
  final bool isAlphabetical;

  /// The languages its cards are written in.
  final List<String> languageCodes;
  final LocalizedText names;

  /// The variant offered first: every card of the theme.
  SamplePart get whole => split?.whole ?? SamplePart.all;

  /// The parts written in a file each.
  List<SamplePart> get parts => split?.parts ?? const [SamplePart.all];

  /// The variants offered to the user, the whole first.
  List<SamplePart> get variants => switch (split) {
    null => const [SamplePart.all],
    final split => [split.whole, ...split.parts],
  };

  /// The parts whose files hold the cards of [variant].
  List<SamplePart> partsOf(SamplePart variant) =>
      variant == whole ? parts : [variant];

  String assetFor(SamplePart part, String languageCode) =>
      'assets/samples/$id/$languageCode/${part.id}.${format.extension}';

  /// Read only to create a group or to show it before: not worth keeping in
  /// the cache of the bundle.
  Future<Uint8List> load(SamplePart part, String languageCode) async {
    final data = await rootBundle.load(assetFor(part, languageCode));
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}

/// How the file of a part of a sample theme is written.
enum SampleFormat {
  /// A `.txt` file in the format of the bulk add: one `front;back` line per
  /// card.
  text('txt'),

  /// A `.zip` file in the format of a group file, which holds images.
  groupFile('zip');

  const SampleFormat(this.extension);

  final String extension;
}
