import 'package:flutter/services.dart';

import 'sample_variant.dart';

/// A theme of sample groups, the groups of example cards shipped with the
/// app. Its cards are split into parts, one text file per part and language
/// in the format of the bulk add; its whole gathers all the parts, so that
/// each card is written once.
enum SampleTheme {
  capitals(
    languageCodes: ['en', 'fr'],
    whole: SampleVariant.world,
    parts: [
      SampleVariant.africa,
      SampleVariant.americas,
      SampleVariant.asia,
      SampleVariant.europe,
      SampleVariant.oceania,
    ],
    isAlphabetical: true,
  );

  const SampleTheme({
    required this.languageCodes,
    required this.whole,
    required this.parts,
    required this.isAlphabetical,
  });

  final List<String> languageCodes;

  /// The variant that has no file of its own: every part together.
  final SampleVariant whole;

  /// The variants written in a file each.
  final List<SampleVariant> parts;

  /// Whether its cards are sorted by their front, whatever the order of the
  /// lines in the files. Otherwise they keep that order, part after part.
  final bool isAlphabetical;

  /// The variants offered to the user, the whole first.
  List<SampleVariant> get variants => [whole, ...parts];

  /// The parts whose files hold the cards of [variant].
  List<SampleVariant> partsOf(SampleVariant variant) =>
      variant == whole ? parts : [variant];

  String assetFor(SampleVariant part, String languageCode) =>
      'assets/samples/$name/$languageCode/${part.name}.txt';

  /// Read only to create a group or to show it before: not worth keeping in
  /// the cache of the bundle.
  Future<String> load(SampleVariant part, String languageCode) =>
      rootBundle.loadString(assetFor(part, languageCode), cache: false);
}
