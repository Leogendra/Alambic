import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/whats_new/release_notes.dart';

/// The notes of the releases that have something to say, described by
/// `assets/whats_new.json`: for each version, a few points per language.
class ReleaseNotesCatalog {
  const ReleaseNotesCatalog(this.releases);

  /// Parses [source], in the format of [asset].
  factory ReleaseNotesCatalog.parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    return ReleaseNotesCatalog({
      for (final MapEntry(:key, :value) in json.entries)
        key: ReleaseNotes(
          version: key,
          pointsByLanguage: {
            for (final MapEntry(key: language, value: points)
                in (value as Map<String, dynamic>).entries)
              language: (points as List<dynamic>).cast<String>().toList(),
          },
        ),
    });
  }

  static const String asset = 'assets/whats_new.json';

  /// Read once, before the first frame.
  static Future<ReleaseNotesCatalog> load() async =>
      ReleaseNotesCatalog.parse(await rootBundle.loadString(asset));

  /// The notes by version.
  final Map<String, ReleaseNotes> releases;

  bool get isEmpty => releases.isEmpty;

  /// The notes of [version], or `null` when it has none.
  ReleaseNotes? notesOf(String version) => releases[version];
}
