/// What a face of an imported card keeps: a text, the name of an image in the
/// file it comes from, or both.
class CardFaceContent {
  const CardFaceContent({this.text = '', this.image});

  final String text;
  final String? image;

  bool get isEmpty => text.isEmpty && image == null;

  @override
  bool operator ==(Object other) =>
      other is CardFaceContent && other.text == text && other.image == image;

  @override
  int get hashCode => Object.hash(text, image);
}
