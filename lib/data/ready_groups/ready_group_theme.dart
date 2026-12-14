import 'package:flutter/services.dart';

import 'localized_text.dart';
import 'ready_group_category.dart';
import 'ready_group_part.dart';
import 'ready_group_split.dart';

/// A theme of ready-to-use groups, the groups of example cards shipped with the
/// app. Its cards are in one file per part and language, in its [format]:
/// the parts of its [split], or the single [ReadyGroupPart.all] when it is not
/// split.
class ReadyGroupTheme {
  const ReadyGroupTheme({
    required this.id,
    required this.category,
    required this.split,
    required this.format,
    required this.isAlphabetical,
    required this.languageCodes,
    required this.names,
  });

  /// The name of its folder in `assets/ready_groups/`.
  final String id;
  final ReadyGroupCategory category;

  /// `null` when its cards are not split.
  final ReadyGroupSplit? split;

  /// How the files of its cards are written.
  final ReadyGroupFormat format;

  /// Whether its cards are sorted by their front, whatever the order of the
  /// lines in the files. Otherwise they keep that order, part after part.
  final bool isAlphabetical;

  /// The languages its cards are written in.
  final List<String> languageCodes;
  final LocalizedText names;

  /// The variant offered first: every card of the theme.
  ReadyGroupPart get whole => split?.whole ?? ReadyGroupPart.all;

  /// The parts written in a file each.
  List<ReadyGroupPart> get parts => split?.parts ?? const [ReadyGroupPart.all];

  /// The variants offered to the user, the whole first.
  List<ReadyGroupPart> get variants => switch (split) {
    null => const [ReadyGroupPart.all],
    final split => [split.whole, ...split.parts],
  };

  /// The parts whose files hold the cards of [variant].
  List<ReadyGroupPart> partsOf(ReadyGroupPart variant) =>
      variant == whole ? parts : [variant];

  String assetFor(ReadyGroupPart part, String languageCode) =>
      'assets/ready_groups/$id/$languageCode/${part.id}.${format.extension}';

  /// Read only to create a group or to show it before: not worth keeping in
  /// the cache of the bundle.
  Future<Uint8List> load(ReadyGroupPart part, String languageCode) async {
    final data = await rootBundle.load(assetFor(part, languageCode));
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}

/// How the file of a part of a ready-group theme is written.
enum ReadyGroupFormat {
  /// A `.txt` file in the format of the bulk add: one `front;back` line per
  /// card.
  text('txt'),

  /// A `.zip` file in the format of a group file, which holds images.
  groupFile('zip');

  const ReadyGroupFormat(this.extension);

  final String extension;
}
