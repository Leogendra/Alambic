/// How large a card image is kept: light in storage, in notifications and in
/// an export, and still sharp on the review screen.
abstract final class ImageBounds {
  /// The longest side, in pixels.
  static const int maxSide = 1600;

  /// The JPEG quality of an image scaled down to [maxSide].
  static const int jpegQuality = 85;
}
