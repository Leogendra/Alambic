import 'dart:convert';
import 'dart:typed_data';

/// The text of a CSV file, whose encoding nothing tells.
abstract final class CsvText {
  /// Windows-1252 from 0x80 to 0x9F, where it differs from Latin-1. The five
  /// bytes it leaves undefined give a replacement character.
  static const String _windowsCharacters =
      '€\uFFFD‚ƒ„…†‡ˆ‰Š‹Œ\uFFFDŽ\uFFFD\uFFFD‘’“”•–—˜™š›œ\uFFFDžŸ';

  /// Whether a file that starts with [head] is a text: unlike the other files,
  /// it has no control character but tabs and line breaks.
  static bool isText(Uint8List head) =>
      head.isNotEmpty &&
      head.every(
        (byte) => byte >= 0x20 || byte == 0x09 || byte == 0x0A || byte == 0x0D,
      );

  /// Reads [bytes] as UTF-8, or as Windows-1252 when they are not valid UTF-8:
  /// Excel still saves a "CSV" in it on a Windows in a Western language.
  static String decode(Uint8List bytes) {
    try {
      return utf8.decode(bytes);
    } on FormatException {
      return String.fromCharCodes([
        for (final byte in bytes)
          byte >= 0x80 && byte < 0xA0
              ? _windowsCharacters.codeUnitAt(byte - 0x80)
              : byte,
      ]);
    }
  }
}
