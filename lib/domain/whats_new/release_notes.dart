/// What a release brings, as a few short points per language of the app.
class ReleaseNotes {
  const ReleaseNotes({required this.version, required this.pointsByLanguage});

  /// Language whose points are shown when the app speaks one with none.
  static const String fallbackLanguageCode = 'en';

  /// The version the notes are about ("1.3.0").
  final String version;

  /// The points, in the order they are shown, by language code.
  final Map<String, List<String>> pointsByLanguage;

  List<String> pointsIn(String languageCode) =>
      pointsByLanguage[languageCode] ??
      pointsByLanguage[fallbackLanguageCode] ??
      const [];
}
