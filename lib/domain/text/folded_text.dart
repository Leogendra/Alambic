/// Text read the way a person reads it: without case nor accents.
abstract final class FoldedText {
  /// [text] in lower case, with its accented letters made plain: "Égypte"
  /// gives "egypte", "Œuvre" gives "oeuvre".
  static String fold(String text) {
    final buffer = StringBuffer();
    for (final rune in text.toLowerCase().runes) {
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

  static const Map<String, String> _withoutAccents = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', //
    'æ': 'ae', 'ç': 'c', //
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', //
    'ñ': 'n', //
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o', 'œ': 'oe', //
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', //
    'ý': 'y', 'ÿ': 'y', 'ß': 'ss', //
  };
}
