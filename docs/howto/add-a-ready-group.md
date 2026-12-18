# How-to — Add a ready-to-use group

This procedure adds cards to the catalog of [ready-to-use groups](../lexicon.md#ready-to-use-group): a new [ready-to-use theme](../lexicon.md#ready-to-use-theme), a new part of an existing theme, or a new language. Read [Feature 11](../features/11-ready-groups.md) first: it states how a theme is split into parts, how its whole gathers them, and how its cards are ordered and named.

## Steps

1. Write the cards in `assets/ready_groups/<theme>/<language>/<part>.txt`, one `front;back` line per card, encoded in UTF-8. A theme that is not split has a single file, `all.txt`. With an alphabetical theme, the order of the lines does not matter. For cards with images, give each part a group file instead, `<part>.zip` (see [Feature 12](../features/12-group-files.md)), and set `"format": "group_file"` on the theme in step 3.
2. For a new theme or a new language, declare its folder `assets/ready_groups/<theme>/<language>/` under `flutter: assets:` in `pubspec.yaml`. A folder entry takes every file in it, so a new part of a declared folder needs nothing.
3. Describe it in `assets/ready_groups/catalog.json`:
   - a new theme goes in `themes`, in the place it is listed: its `id` (its folder), its `category`, its `split` (or `null`), its `format` (omitted for `text`), its `order` (`alphabetical` or `file`), its `languages` and its `names`;
   - a new category goes in `categories`, a new way to split in `splits`, with its `label`, its `summary`, its `whole` and its `parts`; a new part of an existing split goes in its `parts`;
   - a new language goes in the `languages` of the theme, its name written in itself in `languages`, and every text the theme uses gets a translation in it.
4. Run `flutter test test/data/ready_group_catalog_test.dart test/application/ready_group_service_test.dart`. The first fails on an id given twice, a language without its name, a text missing in a language of a theme, and a folder missing from `pubspec.yaml`. The second reads every file of every theme and fails on a line that is not accepted, on a variant whose card count differs between languages, and on a card written twice.
5. Add a line to `CHANGELOG.md` and update the catalog of [Feature 11](../features/11-ready-groups.md#catalog).
6. Update the "Ready-to-use groups" section of `website/index.html`: the theme in its category, with its number of cards and its split, and the number of themes in the introduction.

No Dart code and no text of `lib/l10n/` changes: the names of the catalog are in its file.

## What to respect

- Every language of a theme holds the same cards, split the same way: a user who switches the language in the sheet expects the same group, and the catalog tests check it.
- A card is written in one part only, since the whole is the union of the parts and a card in two parts would appear twice in it.
- Every text of a theme (its name, its category, the label, summary and parts of its split) is written in every language of its cards, since the name of a ready-to-use group is built from them in that language. The screens show them in the language of the app when the catalog has it, in that of the cards otherwise.
- A theme in a language with letters outside the accent table of `lib/domain/text/folded_text.dart` needs them added there, or they sort after "z" ([Feature 11](../features/11-ready-groups.md#technical-details)).
