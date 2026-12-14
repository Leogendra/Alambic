/// A text of the ready-group catalog, written in several languages: by language
/// code.
extension type const LocalizedText(Map<String, String> byLanguage) {
  /// The text in [languageCode], or else in [orElse], or else in any
  /// language: the catalog test checks that each text is written in the
  /// languages of the cards that use it.
  String of(String languageCode, {String? orElse}) =>
      byLanguage[languageCode] ??
      byLanguage[orElse] ??
      byLanguage.values.firstOrNull ??
      '';
}
