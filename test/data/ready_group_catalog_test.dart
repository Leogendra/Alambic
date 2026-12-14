import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/ready_groups/localized_text.dart';
import 'package:alambic/data/ready_groups/ready_group_catalog.dart';
import 'package:alambic/data/ready_groups/ready_group_edition.dart';
import 'package:alambic/data/ready_groups/ready_group_part.dart';
import 'package:alambic/features/onboarding/onboarding_screen.dart';
import 'package:alambic/l10n/generated/app_localizations.dart';

import '../support/test_ready_group_catalog.dart';

void main() {
  final catalog = testReadyGroupCatalog;

  group('the catalog file', () {
    test('has no id twice', () {
      void expectUnique(Iterable<String> ids, String kind) =>
          expect(ids.toSet(), hasLength(ids.length), reason: kind);
      expectUnique(catalog.themes.map((theme) => theme.id), 'themes');
      expectUnique(
        catalog.categories.map((category) => category.id),
        'categories',
      );
      expectUnique(catalog.splits.map((split) => split.id), 'splits');
      for (final split in catalog.splits) {
        expectUnique(
          [split.whole, ...split.parts].map((part) => part.id),
          split.id,
        );
      }
    });

    test('names every language of the cards in that language', () {
      for (final languageCode in catalog.languageCodes) {
        expect(catalog.languageNames, contains(languageCode));
      }
    });

    test('writes every text of a theme in each language of its cards', () {
      for (final theme in catalog.themes) {
        final texts = <String, LocalizedText>{
          'names': theme.names,
          'category': theme.category.names,
          if (theme.split case final split?) ...{
            'label': split.label,
            'summary': split.summary,
            for (final part in [split.whole, ...split.parts])
              part.id: part.names,
          },
        };
        for (final languageCode in theme.languageCodes) {
          for (final MapEntry(key: name, value: text) in texts.entries) {
            expect(
              text.byLanguage,
              contains(languageCode),
              reason: '${theme.id} $name',
            );
          }
        }
      }
    });

    test('has its folders declared in pubspec.yaml, one per theme and '
        'language', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- ${ReadyGroupCatalog.asset}\n'));
      for (final theme in catalog.themes) {
        for (final languageCode in theme.languageCodes) {
          expect(
            pubspec,
            contains('- assets/ready_groups/${theme.id}/$languageCode/\n'),
          );
        }
      }
    });

    test('writes the theme of the onboarding in every language of the '
        'app', () {
      final theme = catalog.theme(OnboardingScreen.readyGroupThemeId);
      for (final locale in AppLocalizations.supportedLocales) {
        expect(theme.languageCodes, contains(locale.languageCode));
      }
    });
  });

  group('parse', () {
    String catalogWith(String theme) =>
        '''
        {
          "languages": {"en": "English"},
          "categories": [{"id": "music", "names": {"en": "Music"}}],
          "splits": [],
          "themes": [$theme]
        }
        ''';

    test('reads a theme that is not split as a single part, named after '
        'the theme alone', () {
      final theme = ReadyGroupCatalog.parse(
        catalogWith('''
          {
            "id": "notes",
            "category": "music",
            "split": null,
            "order": "file",
            "languages": ["en"],
            "names": {"en": "Notes"}
          }
          '''),
      ).theme('notes');
      expect(theme.isAlphabetical, isFalse);
      expect(theme.variants, [ReadyGroupPart.all]);
      expect(theme.partsOf(theme.whole), [ReadyGroupPart.all]);
      expect(
        theme.assetFor(theme.whole, 'en'),
        'assets/ready_groups/notes/en/all.txt',
      );
      final ReadyGroupEdition edition = (
        theme: theme,
        variant: theme.whole,
        languageCode: 'en',
      );
      expect(edition.groupName, 'Notes');
    });

    test('names a group of a split theme after its theme and its part', () {
      final theme = catalog.theme('capitals');
      final europe = theme.parts.singleWhere((part) => part.id == 'europe');
      expect(
        (theme: theme, variant: europe, languageCode: 'fr').groupName,
        'Capitales · Europe',
      );
      expect(
        (theme: theme, variant: theme.whole, languageCode: 'en').groupName,
        'Capitals · World',
      );
    });

    test('refuses a reference to a category it does not declare', () {
      expect(
        () => ReadyGroupCatalog.parse(
          catalogWith('''
            {
              "id": "notes",
              "category": "art",
              "split": null,
              "order": "file",
              "languages": ["en"],
              "names": {"en": "Notes"}
            }
            '''),
        ),
        throwsFormatException,
      );
    });
  });
}
