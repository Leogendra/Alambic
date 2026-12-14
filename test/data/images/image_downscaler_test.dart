import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:alambic/data/images/image_downscaler.dart';

void main() {
  const downscaler = ImageDownscaler();

  img.Image opaque(int width, int height, {int numChannels = 3}) =>
      img.Image(width: width, height: height, numChannels: numChannels)
        ..clear(img.ColorRgba8(200, 120, 40, 255));

  img.Image decoded(Uint8List bytes) => img.decodeImage(bytes)!;

  test('a large image is scaled down to 1600 px on its longest side', () async {
    final landscape = await downscaler.downscale(
      img.encodeJpg(opaque(3200, 2000)),
    );
    final portrait = await downscaler.downscale(
      img.encodePng(opaque(1000, 3200)),
    );

    expect((decoded(landscape).width, decoded(landscape).height), (1600, 1000));
    expect((decoded(portrait).width, decoded(portrait).height), (500, 1600));
    expect(ImageDownscaler.extensionOf(landscape), '.jpg');
    expect(ImageDownscaler.extensionOf(portrait), '.jpg');
  });

  test('an image within 1600 px is kept byte for byte', () async {
    final bytes = img.encodePng(opaque(1600, 900));

    expect(await downscaler.downscale(bytes), bytes);
  });

  test('a PNG with transparent pixels stays a PNG with them', () async {
    final image = opaque(2000, 1000, numChannels: 4);
    for (var x = 0; x < 2000; x++) {
      for (var y = 0; y < 100; y++) {
        image.getPixel(x, y).a = 0;
      }
    }

    final scaled = await downscaler.downscale(img.encodePng(image));

    expect(ImageDownscaler.extensionOf(scaled), '.png');
    expect(decoded(scaled).getPixel(0, 0).a, 0);
    expect(decoded(scaled).getPixel(0, 799).a, 255);
  });

  test('a PNG with an alpha channel but no transparent pixel becomes a '
      'JPEG', () async {
    final scaled = await downscaler.downscale(
      img.encodePng(opaque(2000, 1000, numChannels: 4)),
    );

    expect(ImageDownscaler.extensionOf(scaled), '.jpg');
  });

  test(
    'an animated image scaled down keeps its first frame, as a JPEG',
    () async {
      final animation = opaque(2000, 1000)
        ..addFrame(
          img.Image(width: 2000, height: 1000)..clear(img.ColorRgb8(0, 0, 255)),
        );

      final scaled = await downscaler.downscale(img.encodeGif(animation));

      expect(ImageDownscaler.extensionOf(scaled), '.jpg');
      expect(decoded(scaled).numFrames, 1);
      expect(decoded(scaled).getPixel(800, 400).b, lessThan(100));
    },
  );

  test('the EXIF orientation is applied, then dropped', () async {
    final image = opaque(3200, 1600)..exif.imageIfd.orientation = 6;

    final scaled = decoded(await downscaler.downscale(img.encodeJpg(image)));

    expect((scaled.width, scaled.height), (800, 1600));
    expect(scaled.exif.imageIfd.hasOrientation, isFalse);
  });

  test('bytes that are not an image are refused', () {
    expect(
      downscaler.downscale(Uint8List.fromList([1, 2, 3])),
      throwsA(isA<UnreadableImageException>()),
    );
    expect(ImageDownscaler.extensionOf(Uint8List.fromList([1, 2, 3])), '');
  });

  test('an image of more pixels than the cap is refused, even a small '
      'one', () {
    expect(
      const ImageDownscaler(maxPixels: 100 * 100 - 1)
          .downscale(img.encodePng(opaque(100, 100))),
      throwsA(isA<ImageTooLargeException>()),
    );
  });
}
