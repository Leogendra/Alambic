# Feature 11 — Sample groups

Status: implemented (2026-12-11)

## Goal

Give the user groups of ready-made cards to start from, without typing them: [sample themes](../lexicon.md#sample-theme) such as the capitals of the world, which the user takes whole or one region at a time, in the language of their choice. Adding a theme, a region or a language takes files and names, never a new screen.

Out of scope: images on the cards of a sample group, which a theme of flags would need, and the choice of the group created at the end of the onboarding, which is always the world capitals ([Feature 10](10-onboarding.md#sample-group)).

## Implementation overview

### Catalog

A [sample group](../lexicon.md#sample-group) is made of three choices: its theme, its variant and the language of its cards. The catalog holds one theme so far, the capitals: the country on the front and its capital on the back ("Afghanistan" → "Kabul"), in English and in French.

The capitals come in six variants: the world, then the five regions of the United Nations geoscheme (M49), Africa, Americas, Asia, Europe and Oceania. The geoscheme is a public reference, so a country across two continents is placed where the United Nations place it rather than by a choice of ours: Russia in Europe, Türkiye, Cyprus, Georgia, Armenia, Azerbaijan and Kazakhstan in Asia, Egypt in Africa. The four countries outside the United Nations members follow their region: Kosovo and Vatican City in Europe, the Cook Islands and Niue in Oceania. The 197 countries split into 54 in Africa, 35 in the Americas, 47 in Asia, 45 in Europe and 16 in Oceania.

### Files

Each region of a theme is a text file per language, `assets/samples/<theme>/<language>/<region>.txt`, in the format of the bulk add (`front;back`, one card per line), read by the bulk add's parser ([Feature 3](3-cards.md)). The world has no file: it gathers every region of the theme. Each country is therefore written once per language, and correcting a capital changes one line.

The cards of the capitals are sorted alphabetically by their front, whatever the case and the accents: "Égypte" comes among the E, between "Danemark" and "Espagne". The order of the lines in a file therefore does not matter. This order is the [queue](../lexicon.md#queue) of the group created. A theme can instead keep the order of its files, part after part, for cards that build on one another.

A file is read without the asset cache, since it is only needed to show a group or to create it.

### Choosing a sample group

"New", in the Groups tab, lists under "From an example" one tile per theme, named in the language of the app, with the line "World or by region" ([Feature 4](4-groups.md#groups-tab)). Touching a theme opens a sheet, which holds from top to bottom:

- the variants, two by two, World first and selected when the sheet opens;
- the language of the cards, one segment per language named in itself ("English", "Français"), the language of the app by default, whatever the language picked afterwards;
- a panel showing the group the choices make: its name, its number of cards and its first three cards ("Afghanistan → Kabul"), updated at each choice. While the cards of a new choice are read, it keeps showing the previous ones, so that the sheet keeps its height;
- "Create the group", which creates the group with its cards waiting, then opens its page.

### Name and creation

A sample group is named after its theme and its variant, in the language of its cards: "Capitals · Europe", "Capitales · Monde". The names of the themes and of the regions are translated once each and reused by every theme. A later change of the language of the app does not rename the group.

When a group already bears that name, its page opens as it is, cards untouched, instead of creating the group a second time, so that picking the same choice twice makes no duplicate. Once created, a sample group is an ordinary group, which can be renamed or deleted.

A sample group follows the global preset of the moment, its back is off and it does not distill. Its cards are [pending](../lexicon.md#pending), in the order above.

## Acceptance criteria

- [x] "New" offers one tile per theme; its sheet offers the world and each region, and each language of the theme.
- [x] The sheet opens on the world, in the language of the app when the theme is written in it, and shows the name of the group, its number of cards and its first three cards, updated at each choice.
- [x] The sheet keeps its height while the cards of a new choice are read.
- [x] "Create the group" creates the group "<theme> · <variant>", named in the language of its cards, with its cards pending in alphabetical order, then opens it.
- [x] A group already bearing that name is opened unchanged, and no group is created.
- [x] The world capitals gather the five regions: 197 cards, "Afghanistan" first.
- [x] Every file of the catalog is read without a rejected line, each variant has as many cards in every language, and no card appears twice in a theme.
- [x] A country across two continents is placed as in the United Nations geoscheme.

## Test strategy

- The alphabetical order, whatever the case and the accents, is tested as pure logic.
- The catalog is tested on the asset files themselves, through the service, for every theme and every language: no rejected line, as many cards per variant in every language, no card twice, the world gathering the regions in alphabetical order, a region read alone, and the countries across two continents.
- What a creation stores (the order, pending cards, the global preset, no back, no distillation) and a name already taken are tested on the service, over an in-memory database.
- "New" is driven on the tab, read back from the database: the theme offered (captured), the sheet opened on the world in the language of the app (captured), its height kept while a region is read, a region in another language than the app created and opened (captured), and a name already taken opened unchanged.

## File mapping

- `assets/samples/` — the cards, one folder per theme and per language.
- `lib/data/samples/` — the catalog: themes, variants, editions, and the reading of the files.
- `lib/application/groups/sample_group_service.dart` — the cards of an edition and the creation of its group, shared with the onboarding.
- `lib/domain/text/folded_text.dart` — the order whatever the case and the accents, shared with the typed answer.
- `lib/app/formatting/sample_group_labels.dart` — the names of the themes, of the variants and of the groups.
- `lib/features/groups/new_group_dialog.dart` and `lib/features/groups/sample_group_sheet.dart` — the choice of a theme, then of a variant and a language.

## Technical details

The name of a group is built from the texts of the language of its cards (`lookupAppLocalizations`), not from those of the app, which is how a French group gets a French name in an English app.

The order folds the accents through a table of the Latin letters met in the catalog. A letter outside the table is compared as it is, which would put it after "z": a theme in a language with other letters needs them added to the table.
