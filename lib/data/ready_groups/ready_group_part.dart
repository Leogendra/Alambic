import 'localized_text.dart';

/// A selection of the cards of a ready-group theme: one of the parts its cards
/// are split into, such as a continent, or their whole.
class ReadyGroupPart {
  const ReadyGroupPart({required this.id, required this.names});

  /// The single part of a theme that is not split: every card of the theme,
  /// in the file `all`. It has no name of its own.
  static const ReadyGroupPart all = ReadyGroupPart(
    id: 'all',
    names: LocalizedText({}),
  );

  /// The name of its file, without its extension.
  final String id;
  final LocalizedText names;
}
