import 'dart:typed_data';

/// A group as it travels in a file: its name and its cards in order, with
/// their images. It carries no progression and no setting, since it is made
/// to be given to someone else.
class GroupFile {
  const GroupFile({
    required this.name,
    required this.cards,
    this.images = const {},
  });

  final String name;
  final List<GroupFileCard> cards;

  /// The images the cards refer to, by the name they have in the file.
  final Map<String, Uint8List> images;
}

/// A card of a [GroupFile]: each face is text, an image name, or both.
class GroupFileCard {
  const GroupFileCard({
    this.frontText,
    this.frontImage,
    this.backText,
    this.backImage,
  });

  final String? frontText;
  final String? frontImage;
  final String? backText;
  final String? backImage;
}
