/// Text read the way a person reads it: without case nor accents.
abstract final class FoldedText {
  /// [text] in lower case, with its accented letters made plain: "Égypte"
  /// gives "egypte", "Œuvre" gives "oeuvre", "Chișinău" gives "chisinau".
  /// Combining accents, typed after their letter, are dropped.
  static String fold(String text) {
    final buffer = StringBuffer();
    for (final rune in text.toLowerCase().runes) {
      if (_isCombiningAccent(rune)) {
        continue;
      }
      final character = String.fromCharCode(rune);
      buffer.write(_withoutAccents[character] ?? character);
    }
    return buffer.toString();
  }

  /// Orders [a] and [b] alphabetically whatever their case and accents, so
  /// that "Égypte" comes between "Danemark" and "Espagne". Texts that fold
  /// alike keep a fixed order, the one of their exact characters.
  static int compare(String a, String b) {
    final folded = fold(a).compareTo(fold(b));
    return folded != 0 ? folded : a.compareTo(b);
  }

  static bool _isCombiningAccent(int rune) => rune >= 0x300 && rune <= 0x36f;

  /// Latin-1 and Latin Extended-A, with the Romanian comma letters of
  /// Latin Extended-B.
  static const Map<String, String> _withoutAccents = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', //
    'æ': 'ae', 'ç': 'c', //
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', //
    'ñ': 'n', //
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o', 'œ': 'oe', //
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', //
    'ý': 'y', 'ÿ': 'y', 'ß': 'ss', //
    'ā': 'a', 'ă': 'a', 'ą': 'a', //
    'ć': 'c', 'ĉ': 'c', 'ċ': 'c', 'č': 'c', //
    'ď': 'd', 'đ': 'd', //
    'ē': 'e', 'ĕ': 'e', 'ė': 'e', 'ę': 'e', 'ě': 'e', //
    'ĝ': 'g', 'ğ': 'g', 'ġ': 'g', 'ģ': 'g', //
    'ĥ': 'h', 'ħ': 'h', //
    'ĩ': 'i', 'ī': 'i', 'ĭ': 'i', 'į': 'i', 'ı': 'i', 'ĳ': 'ij', //
    'ĵ': 'j', 'ķ': 'k', 'ĸ': 'k', //
    'ĺ': 'l', 'ļ': 'l', 'ľ': 'l', 'ŀ': 'l', 'ł': 'l', //
    'ń': 'n', 'ņ': 'n', 'ň': 'n', 'ŉ': 'n', 'ŋ': 'n', //
    'ō': 'o', 'ŏ': 'o', 'ő': 'o', //
    'ŕ': 'r', 'ŗ': 'r', 'ř': 'r', //
    'ś': 's', 'ŝ': 's', 'ş': 's', 'š': 's', 'ſ': 's', 'ș': 's', //
    'ţ': 't', 'ť': 't', 'ŧ': 't', 'ț': 't', //
    'ũ': 'u', 'ū': 'u', 'ŭ': 'u', 'ů': 'u', 'ű': 'u', 'ų': 'u', //
    'ŵ': 'w', 'ŷ': 'y', //
    'ź': 'z', 'ż': 'z', 'ž': 'z', //
  };
}
