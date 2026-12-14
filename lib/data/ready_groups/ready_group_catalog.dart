import 'dart:convert';

import 'package:flutter/services.dart';

import 'localized_text.dart';
import 'ready_group_category.dart';
import 'ready_group_part.dart';
import 'ready_group_split.dart';
import 'ready_group_theme.dart';

/// The ready-group themes shipped with the app, described by
/// `assets/ready_groups/catalog.json`: the languages of their cards, their
/// categories, the splits they share and the themes themselves, in the
/// order they are shown.
class ReadyGroupCatalog {
  const ReadyGroupCatalog({
    required this.languageNames,
    required this.categories,
    required this.splits,
    required this.themes,
  });

  /// Parses [source], in the format of [asset]. Throws a [FormatException]
  /// on a reference to a category or a split it does not declare.
  factory ReadyGroupCatalog.parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final categories = [
      for (final category in _objects(json['categories']))
        ReadyGroupCategory(
          id: category['id'] as String,
          names: _text(category['names']),
        ),
    ];
    final splits = [
      for (final split in _objects(json['splits']))
        ReadyGroupSplit(
          id: split['id'] as String,
          label: _text(split['label']),
          summary: _text(split['summary']),
          whole: _part(split['whole']),
          parts: [for (final part in _objects(split['parts'])) _part(part)],
        ),
    ];
    final themes = [
      for (final theme in _objects(json['themes']))
        ReadyGroupTheme(
          id: theme['id'] as String,
          category: _byId(
            categories,
            (category) => category.id,
            theme['category'],
          ),
          split: theme['split'] == null
              ? null
              : _byId<ReadyGroupSplit>(
                  splits,
                  (split) => split.id,
                  theme['split'],
                ),
          format: switch (theme['format']) {
            null || 'text' => ReadyGroupFormat.text,
            'group_file' => ReadyGroupFormat.groupFile,
            final format => throw FormatException('Unknown format "$format"'),
          },
          isAlphabetical: switch (theme['order']) {
            'alphabetical' => true,
            'file' => false,
            final order => throw FormatException('Unknown order "$order"'),
          },
          languageCodes: (theme['languages'] as List<dynamic>)
              .cast<String>()
              .toList(),
          names: _text(theme['names']),
        ),
    ];
    return ReadyGroupCatalog(
      languageNames: (json['languages'] as Map<String, dynamic>)
          .cast<String, String>(),
      categories: categories,
      splits: splits,
      themes: themes,
    );
  }

  static const String asset = 'assets/ready_groups/catalog.json';

  /// Read once, before the first frame.
  static Future<ReadyGroupCatalog> load() async =>
      ReadyGroupCatalog.parse(await rootBundle.loadString(asset, cache: false));

  /// The name of each language of the cards, written in that language
  /// ("Français").
  final Map<String, String> languageNames;
  final List<ReadyGroupCategory> categories;
  final List<ReadyGroupSplit> splits;
  final List<ReadyGroupTheme> themes;

  /// Every language some theme is written in.
  Set<String> get languageCodes => {
    for (final theme in themes) ...theme.languageCodes,
  };

  ReadyGroupTheme theme(String id) =>
      themes.firstWhere((theme) => theme.id == id);

  List<ReadyGroupTheme> themesIn(String languageCode) => [
    for (final theme in themes)
      if (theme.languageCodes.contains(languageCode)) theme,
  ];

  /// The name of [languageCode] written in that language, or the code
  /// itself when the catalog does not name it.
  String languageName(String languageCode) =>
      languageNames[languageCode] ?? languageCode;

  static Iterable<Map<String, dynamic>> _objects(Object? json) =>
      (json as List<dynamic>).cast<Map<String, dynamic>>();

  static LocalizedText _text(Object? json) =>
      LocalizedText((json as Map<String, dynamic>).cast<String, String>());

  static ReadyGroupPart _part(Object? json) {
    final part = json as Map<String, dynamic>;
    return ReadyGroupPart(
      id: part['id'] as String,
      names: _text(part['names']),
    );
  }

  static T _byId<T>(List<T> items, String Function(T item) idOf, Object? id) =>
      items.firstWhere(
        (item) => idOf(item) == id,
        orElse: () => throw FormatException('Unknown reference "$id"'),
      );
}
