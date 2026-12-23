import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'image_bounds.dart';

/// Scales an image received in a file down to [ImageBounds], as the gallery
/// picker does for an image the user picks.
///
/// The work runs in another isolate, so that the screen keeps moving.
class ImageDownscaler {
  const ImageDownscaler({this.maxPixels = defaultMaxPixels});

  /// 50 million pixels: a 48 MP photo fits. Decoding one takes about 3 s
  /// and 100 MB on a recent phone; 100 MP took 6.5 s and 570 MB.
  static const int defaultMaxPixels = 50 * 1000 * 1000;

  /// Over this count of pixels, an image is refused before it is decoded,
  /// since decoding allocates 4 bytes for each pixel its header declares.
  final int maxPixels;

  /// The bytes untouched when the image is within [ImageBounds.maxSide],
  /// else the image turned the way its EXIF says, scaled down and encoded
  /// again: in PNG when it has transparent pixels, else in JPEG. An animated
  /// image scaled down keeps its first frame only.
  ///
  /// Throws an [UnreadableImageException] for bytes no decoder reads, and an
  /// [ImageTooLargeException] for an image of more than [maxPixels] pixels.
  Future<Uint8List> downscale(Uint8List bytes) =>
      Isolate.run(() => downscaleSync(bytes));

  /// [downscale] in the current isolate, for a caller that already left the
  /// one of the screen.
  Uint8List downscaleSync(Uint8List bytes) => _downscale(bytes, maxPixels);

  /// The extension of the format of [bytes], such as `.jpg`; empty when no
  /// decoder reads them.
  static String extensionOf(Uint8List bytes) =>
      switch (img.findFormatForData(bytes)) {
        img.ImageFormat.invalid || img.ImageFormat.custom => '',
        final format => '.${format.name}',
      };
}

/// Bytes that no decoder reads as an image.
class UnreadableImageException implements Exception {
  const UnreadableImageException();

  @override
  String toString() => 'UnreadableImageException';
}

/// An image whose header declares more pixels than the downscaler accepts.
class ImageTooLargeException implements Exception {
  const ImageTooLargeException(this.width, this.height);

  final int width;
  final int height;

  @override
  String toString() => 'ImageTooLargeException: ${width}x$height';
}

Uint8List _downscale(Uint8List bytes, int maxPixels) {
  final decoder = img.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (decoder == null || info == null) {
    throw const UnreadableImageException();
  }
  if (info.width * info.height > maxPixels) {
    throw ImageTooLargeException(info.width, info.height);
  }
  if (max(info.width, info.height) <= ImageBounds.maxSide) {
    return bytes;
  }
  var image = decoder.decode(bytes, frame: 0);
  if (image == null) {
    throw const UnreadableImageException();
  }
  final orientation = image.exif.imageIfd.orientation;
  if (orientation != null && orientation != 1) {
    image = img.bakeOrientation(image);
  }
  final landscape = image.width >= image.height;
  final scaled = img.copyResize(
    image.hasPalette ? image.convert(numChannels: image.numChannels) : image,
    width: landscape ? ImageBounds.maxSide : null,
    height: landscape ? null : ImageBounds.maxSide,
    interpolation: img.Interpolation.average,
  )..exif = img.ExifData();
  return _hasTransparency(scaled)
      ? img.encodePng(scaled)
      : img.encodeJpg(scaled, quality: ImageBounds.jpegQuality);
}

bool _hasTransparency(img.Image image) =>
    image.hasAlpha && image.any((pixel) => pixel.a < image.maxChannelValue);
