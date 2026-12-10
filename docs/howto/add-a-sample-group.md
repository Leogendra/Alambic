# How-to — Add a sample group

This procedure adds cards to the catalog of [sample groups](../lexicon.md#sample-group): a new [sample theme](../lexicon.md#sample-theme), a new region of an existing theme, or a new language. Read [Feature 11](../features/11-sample-groups.md) first: it states how a theme is split into parts, how its whole gathers them, and how its cards are ordered and named.

## Steps

1. Write the cards in `assets/samples/<theme>/<language>/<part>.txt`, one `front;back` line per card, encoded in UTF-8. With an alphabetical theme, the order of the lines does not matter.
2. For a new theme or a new language, declare its folder `assets/samples/<theme>/<language>/` under `flutter: assets:` in `pubspec.yaml`. A folder entry takes every file in it, so a new part of a declared folder needs nothing.
3. For a new theme, add its value to `SampleTheme` (`lib/data/samples/sample_theme.dart`), with its languages, its whole, its parts and whether it is alphabetical. For a new region, add it to `SampleVariant`. For a new language, add its code to the `languageCodes` of the theme.
4. Name each new theme and variant in `lib/l10n/app_en.arb`, then in `lib/l10n/app_fr.arb`, and add it to the `switch` of `lib/app/formatting/sample_group_labels.dart`. Run `flutter pub get` to generate the texts.
5. Run `flutter test test/application/sample_group_service_test.dart`. Its catalog tests read every file of every theme and fail on a rejected line, on a variant whose card count differs between languages, and on a card written twice.
6. Add a line to `CHANGELOG.md` and update the catalog of [Feature 11](../features/11-sample-groups.md#catalog).

## What to respect

- Every language of a theme holds the same cards, split the same way: a user who switches the language in the sheet expects the same group, and the catalog tests check it.
- A card is written in one part only, since the whole is the union of the parts and a card in two parts would appear twice in it.
- The name of a theme and of a variant is translated in every language of the app, since the name of a sample group is built from them in the language of its cards.
- A theme in a language with letters outside the accent table of `lib/domain/text/folded_text.dart` needs them added there, or they sort after "z" ([Feature 11](../features/11-sample-groups.md#technical-details)).
