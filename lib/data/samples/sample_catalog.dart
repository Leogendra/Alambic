import 'dart:convert';

import 'package:flutter/services.dart';

import 'localized_text.dart';
import 'sample_category.dart';
import 'sample_part.dart';
import 'sample_split.dart';
import 'sample_theme.dart';

/// The sample themes shipped with the app, described by
/// `assets/samples/catalog.json`: the languages of their cards, their
/// categories, the splits they share and the themes themselves, in the
/// order they are shown.
class SampleCatalog {
  const SampleCatalog({
    required this.languageNames,
    required this.categories,
    required this.splits,
    required this.themes,
  });

  /// Parses [source], in the format of [asset]. Throws a [FormatException]
  /// on a reference to a category or a split it does not declare.
  factory SampleCatalog.parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final categories = [
      for (final category in _objects(json['categories']))
        SampleCategory(
          id: category['id'] as String,
          names: _text(category['names']),
        ),
    ];
    final splits = [
      for (final split in _objects(json['splits']))
        SampleSplit(
          id: split['id'] as String,
          label: _text(split['label']),
          summary: _text(split['summary']),
          whole: _part(split['whole']),
          parts: [for (final part in _objects(split['parts'])) _part(part)],
        ),
    ];
    final themes = [
      for (final theme in _objects(json['themes']))
        SampleTheme(
          id: theme['id'] as String,
          category: _byId(
            categories,
            (category) => category.id,
            theme['category'],
          ),
          split: theme['split'] == null
              ? null
              : _byId<SampleSplit>(splits, (split) => split.id, theme['split']),
          format: switch (theme['format']) {
            null || 'text' => SampleFormat.text,
            'group_file' => SampleFormat.groupFile,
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
    return SampleCatalog(
      languageNames: (json['languages'] as Map<String, dynamic>)
          .cast<String, String>(),
      categories: categories,
      splits: splits,
      themes: themes,
    );
  }

  static const String asset = 'assets/samples/catalog.json';

  /// Read once, before the first frame.
  static Future<SampleCatalog> load() async =>
      SampleCatalog.parse(await rootBundle.loadString(asset, cache: false));

  /// The name of each language of the cards, written in that language
  /// ("Français").
  final Map<String, String> languageNames;
  final List<SampleCategory> categories;
  final List<SampleSplit> splits;
  final List<SampleTheme> themes;

  /// Every language some theme is written in.
  Set<String> get languageCodes => {
    for (final theme in themes) ...theme.languageCodes,
  };

  SampleTheme theme(String id) => themes.firstWhere((theme) => theme.id == id);

  List<SampleTheme> themesIn(String languageCode) => [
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

  static SamplePart _part(Object? json) {
    final part = json as Map<String, dynamic>;
    return SamplePart(id: part['id'] as String, names: _text(part['names']));
  }

  static T _byId<T>(List<T> items, String Function(T item) idOf, Object? id) =>
      items.firstWhere(
        (item) => idOf(item) == id,
        orElse: () => throw FormatException('Unknown reference "$id"'),
      );
}
