import 'ready_group_part.dart';
import 'ready_group_theme.dart';

/// A variant of a ready-group theme in one of its languages: the cards of one
/// ready-to-use group.
typedef ReadyGroupEdition = ({
  ReadyGroupTheme theme,
  ReadyGroupPart variant,
  String languageCode,
});

extension ReadyGroupEditionName on ReadyGroupEdition {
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
