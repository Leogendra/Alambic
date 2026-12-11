import 'localized_text.dart';

/// A selection of the cards of a sample theme: one of the parts its cards
/// are split into, such as a region of the world, or their whole.
class SamplePart {
  const SamplePart({required this.id, required this.names});

  /// The single part of a theme that is not split: every card of the theme,
  /// in the file `all.txt`. It has no name of its own.
  static const SamplePart all = SamplePart(id: 'all', names: LocalizedText({}));

  /// The name of its file, without `.txt`.
  final String id;
  final LocalizedText names;
}
