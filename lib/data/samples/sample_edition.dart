import 'sample_part.dart';
import 'sample_theme.dart';

/// A variant of a sample theme in one of its languages: the cards of one
/// sample group.
typedef SampleEdition = ({
  SampleTheme theme,
  SamplePart variant,
  String languageCode,
});

extension SampleEditionName on SampleEdition {
  /// The name of its group, in the language of its cards, whatever the
  /// language of the app: "Capitales · Europe" for the French capitals of
  /// Europe, the theme alone when it is not split.
  String get groupName {
    final themeName = theme.names.of(languageCode);
    return theme.split == null
        ? themeName
        : '$themeName · ${variant.names.of(languageCode)}';
  }
}
