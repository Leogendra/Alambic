import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/whats_new/release_notes_catalog.dart';
import 'package:alambic/l10n/generated/app_localizations.dart';

void main() {
  final catalog = ReleaseNotesCatalog.parse(
    File(ReleaseNotesCatalog.asset).readAsStringSync(),
  );

  test('the version of pubspec.yaml has notes', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version: (\d+\.\d+\.\d+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1)!;
    expect(catalog.notesOf(version), isNotNull);
  });

  test('every release has a few points in each language of the app', () {
    for (final notes in catalog.releases.values) {
      for (final locale in AppLocalizations.supportedLocales) {
        expect(
          notes.pointsByLanguage.containsKey(locale.languageCode),
          isTrue,
          reason: '${notes.version} in ${locale.languageCode}',
        );
        expect(
          notes.pointsIn(locale.languageCode).length,
          inInclusiveRange(1, 5),
          reason: '${notes.version} in ${locale.languageCode}',
        );
      }
    }
  });

  test('parses the notes by version and language', () {
    final parsed = ReleaseNotesCatalog.parse(
      '{"2.0.0": {"en": ["A", "B"], "fr": ["C"]}}',
    );
    expect(parsed.notesOf('2.0.0')!.pointsIn('en'), ['A', 'B']);
    expect(parsed.notesOf('2.0.0')!.pointsIn('fr'), ['C']);
    expect(parsed.notesOf('1.0.0'), isNull);
  });
}
