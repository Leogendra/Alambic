# Feature 11 — Ready-to-use groups

Status: implemented (2026-12-11)

## Goal

Give the user ready-to-use groups of ready-made cards to start from, without typing them: [ready-to-use themes](../lexicon.md#ready-to-use-theme) such as the capitals of the world, which the user takes whole or one continent at a time, in the language of their choice. Adding a theme, a part or a language takes files and lines of the catalog file, never code.

The onboarding creates no ready-to-use group: it points out "New" ([Feature 10](10-onboarding.md)).

## Implementation overview

### Catalog

A [ready-to-use group](../lexicon.md#ready-to-use-group) is made of three choices: its theme, its variant and the language of its cards. The catalog holds fifteen themes in five categories, in English and in French, except four about France, which are in French only. They are listed under [Themes](#themes).

The catalog is described by one file, `assets/ready_groups/catalog.json`, read once before the first frame:

- `languages`: each language of the cards, named in itself ("Français");
- `categories`: the headings of the themes, named in each language;
- `splits`: the ways to split a theme, shared by the themes split so, each with the title of the choice ("Continent"), the line under its themes ("World or by continent"), its whole and its parts, named in each language;
- `themes`: each theme, in the order of the page, with its category, its split or `null`, its format (`text`, the default, or `group_file`), its order (`alphabetical` or `file`), its languages and its name in each.

A theme refers to its category and its split by their id. A theme that is not split is a single file, `all`, offered without a choice of variant, and its group is named after the theme alone.

The capitals come in six variants: the world, then the five continents as the regions of the United Nations geoscheme (M49) draw them: Africa, America, Asia, Europe and Oceania. The geoscheme is a public reference, so a country across two continents is placed where the United Nations place it rather than by a choice of ours: Russia in Europe, Türkiye, Georgia, Armenia, Azerbaijan and Kazakhstan in Asia, Egypt in Africa. Cyprus is the one exception: it is placed in Europe, where the geoscheme puts it in Asia. The countries are the 193 members of the United Nations, its two observer states and Kosovo: Vatican City and Kosovo in Europe, Palestine in Asia. The 196 countries split into 54 in Africa, 35 in America, 47 in Asia, 46 in Europe and 14 in Oceania.

### Themes

Every theme is built from a public reference, not from memory, and each card is written once per language, in the wording of that language's sources. The French regional capitals, the French departments, their prefectures and the French presidents have no English cards: a reader of English has no use for them, and the French names are the ones that count. Their names stay written in English as well, for the list of an English app that picks the French cards.

| Category | Theme | Cards | Variants | Source |
|---|---|---|---|---|
| Geography | Capitals (country → capital) | 196 | the world, 5 continents | UN geoscheme and Journal officiel, above |
| Geography | Flags (flag → country) | 196 | the world, 5 continents | same countries as the capitals, flags of `countries.json` |
| Geography | French regional capitals (region → chef-lieu) | 18 | none | INSEE, official geographic code 2026 |
| Geography | French departments (code → name) | 101 | all of France, 4 zones (overseas with the southeast) | INSEE, official geographic code 2026 |
| Geography | French department prefectures (department → prefecture) | 101 | same as the French departments | INSEE, official geographic code 2026 (chef-lieu) |
| Geography | US state capitals (state → capital) | 50 | all states, 4 census regions | US Census Bureau regions, Wikidata |
| History | French presidents (name → term) | 25 | none | elysee.fr |
| History | US presidents (name → term) | 45 | none | Library of Congress |
| Science | Chemical symbols (symbol → element) | 118 | all elements, 4 groups of periods | Wikidata, checked against PubChem |
| Science | Atomic numbers (element → number) | 118 | all elements, 4 groups of periods | same |
| Codes and alphabets | Morse code (character → code) | 36 | none | ITU-R M.1677-1 |
| Codes and alphabets | Braille (letter → cell) | 26 | none | ICEB (UEB 2024) and CBFU |
| Codes and alphabets | NATO alphabet (letter → word) | 26 | none | NATO, EU SERA.14020 (ICAO table) |
| Culture | Zodiac signs (sign → dates) | 12 | none | fr.wikipedia, tropical zodiac |
| Culture | Greek gods (god → domain) | 34 | none | en and fr Wikipedia, Theoi |

The geography themes are alphabetical. The others keep the order of their files, which is the order of the subject (atomic number, chronology, alphabet, zodiac), so that a distillation introduces them in that order. The chemical symbols and the atomic numbers keep the order of the periods, grouped as 1 to 3, 4 and 5, 6 and 7.

Choices that follow from the typed answer ([Feature 7](7-notifications.md)), which ignores case, accents, spaces, hyphens and apostrophes but nothing else:

- a range of dates is written with an ASCII hyphen ("1879-1887", "March 21 - April 20"), since an en dash would have to be typed;
- Morse is written with "·" (U+00B7) and "−" (U+2212), since typing "-" would be ignored and "A" would read as "E";
- an answer holds one quantity or two joined by "and", never a list with commas, since a comma has to be typed.

Two cards go stale: the term of the current French president ("depuis 2017") and of the current US president ("since 2025", second term). They are corrected by hand when the office changes. The zodiac dates differ by a day between sources, so one source was used for both languages.

### Files

Each part of a theme is a file per language, `assets/ready_groups/<theme>/<language>/<part>.<extension>`, in the format of the theme. A `text` theme has `.txt` files in the format of the bulk add (`front;back`, one card per line), read by the bulk add's parser ([Feature 3](3-cards.md)). A `group_file` theme has `.zip` files in the format of the [group files](12-group-files.md), read by the same decoder as an import: it is the format of a theme whose cards hold images, such as the flags (an image on the front, the name of the country on the back). The world has no file: it gathers every part of the theme, a card written in two parts (same front and same back) kept once; two cards that only share their front are both kept. Each country is therefore written once per language, and correcting a capital changes one line.

The cards of the capitals are sorted alphabetically by their front, or by their back when the front is an image alone (the flags), whatever the case and the accents: "Égypte" comes among the E, between "Danemark" and "Espagne". The order of the lines in a file therefore does not matter. This order is the [queue](../lexicon.md#queue) of the group created. A theme can instead keep the order of its files, part after part, for cards that build on one another.

The flags have no file for the world either, so a zip file holds one continent only: it is a valid group file that the user can also import by hand. The images of each flag keep the code of the country as their name, the same in every part, so that gathering the parts never makes two images collide. `assets/countrybuild/build_zips.py` builds them.

A file is read without the asset cache, since it is only needed to show a group or to create it.

### Choosing a ready-to-use group

"New", in the Groups tab, offers "Ready-to-use group", with "Browse by theme", beside "Empty group" ([Feature 4](4-groups.md#groups-tab)). It opens the "Ready-to-use groups" page, which lists the themes written in the language of the cards, in one panel per category under its name, one row each, named in the language of the app, with the line of their split ("World or by continent"). A text the catalog does not write in the language of the app is shown in that of the cards.

The language of the cards is the language the user reads. It is a pill at the right of the title bar, named in itself ("English", "Français"; read out as "Cards in English"), shown when the catalog has more than one language. It opens a sheet titled "Cards in", with one tile per language of the catalog, the language of the app first, then the others by their name, each with its number of groups. The page opens on the language of the app when a theme is written in it, on the first of the others otherwise, and keeps the language picked until it is closed.

Touching a theme opens a sheet, in the language of the page, which holds from top to bottom:

- the title of the split ("Continent") as the title of the sheet, then the variants, two by two, World first and selected when the sheet opens; a theme that is not split is titled with its name and has no variants;
- a panel showing the group the choices make: its name, its number of cards and, under "First cards", its first three cards ("Afghanistan → Kabul"), updated at each choice. While the cards of a new choice are read, it keeps showing the previous ones, so that the sheet keeps its height;
- "Create the group", which creates the group with its cards waiting, then opens its page in place of "Ready-to-use groups", so that going back returns to the Groups tab.

### Name and creation

A ready-to-use group is named after its theme and its variant, in the language of its cards: "Capitals · Europe", "Capitales · Monde". The names of the themes and of the parts are written once each in the catalog, and the parts of a split are reused by every theme split so. A later change of the language of the app does not rename the group.

When a group already bears that name, its page opens as it is, cards untouched, instead of creating the group a second time, so that picking the same choice twice makes no duplicate. Once created, a ready-to-use group is an ordinary group, which can be renamed or deleted.

A ready-to-use group follows the global review schedule of the moment, its back is off and it does not distill. Its cards are [pending](../lexicon.md#pending), in the order above.

## Acceptance criteria

- [x] "New" offers "Empty group", "Ready-to-use group" and "Import a group"; "Ready-to-use group" opens the "Ready-to-use groups" page, which lists the themes written in the language of the cards, under their category.
- [x] The page opens on the language of the app; the pill of the title bar offers each language of the catalog, the app's first, with its number of groups, and the list follows the language picked.
- [x] The sheet of a theme offers the world and each continent, and no choice of language: its cards are in the language of the page.
- [x] The sheet opens on the world and shows the name of the group, its number of cards and its first three cards, updated at each choice.
- [x] The sheet keeps its height while the cards of a new choice are read.
- [x] "Create the group" creates the group "<theme> · <variant>", named in the language of its cards, with its cards pending in alphabetical order, then opens it in place of "Ready-to-use groups".
- [x] A group already bearing that name is opened unchanged, and no group is created.
- [x] The world capitals gather the five continents: 196 cards, "Afghanistan" first.
- [x] Every file of the catalog is read without a rejected line, each variant has as many cards in every language, and no card appears twice in a theme.
- [x] A country across two continents is placed as in the United Nations geoscheme, except Cyprus, placed in Europe.
- [x] The catalog file gives no id twice, names each language of the cards, writes every text of a theme in each of its languages, and has the folder of each theme and language declared in `pubspec.yaml`.
- [x] A theme that is not split is read from `all`, and its group is named after the theme alone.
- [x] The flags gather the five continents: 196 cards with an image on the front and the country on the back, "Afghanistan" first, the same countries as the capitals.
- [x] A group of flags is created with the image of each card.
- [x] The preview of a card shows a thumbnail in place of an image, and an icon when the image cannot be read.

## Test strategy

- The alphabetical order, whatever the case and the accents, is tested as pure logic.
- The catalog file is tested on itself: unique ids, the names of the languages, every text in each language of its themes, the folders declared in `pubspec.yaml`, the theme of the onboarding in every language of the app. Its parsing is tested on inline catalogs: a theme that is not split, an unknown category rejected.
- The cards are tested on the asset files themselves, through the service, for every theme and every language: no rejected line, as many cards per variant in every language, the world gathering the continents in alphabetical order, a continent read alone, and the countries across two continents. A whole read from fake parts keeps once a card written in two parts, and both cards sharing only their front.
- What a creation stores (the order, pending cards, the global review schedule, no back, no distillation) and a name already taken are tested on the service, over an in-memory database.
- "New" is driven on the tab, read back from the database: the kinds of group offered (captured), "Ready-to-use groups" in the language of the app (captured), the choice of the language from the title bar (captured), the sheet opened on the world with no choice of language (captured), its height kept while a continent is read, a continent in another language than the app created and opened in place of "Ready-to-use groups" (captured), and a name already taken opened unchanged.

## File mapping

- `assets/ready_groups/catalog.json` — the catalog: languages, categories, splits and themes.
- `assets/ready_groups/` — the cards, one folder per theme and per language.
- `assets/countrybuild/` — the script that builds the zip files of the flags.
- `lib/data/ready_groups/` — the catalog read from its file (`ReadyGroupCatalog`), its themes, splits, parts and editions, and the name of a group (`ReadyGroupTheme`, `ReadyGroupSplit`, `ReadyGroupPart`, `ReadyGroupEdition`).
- `lib/application/groups/ready_group_providers.dart` — the catalog, overridden at startup, and the cards of an edition.
- `lib/application/groups/ready_group_service.dart` — the group of an edition, read from its files, and its creation through the group file import.
- `lib/domain/text/folded_text.dart` — the order whatever the case and the accents, shared with the typed answer.
- `lib/app/formatting/ready_group_labels.dart` — a text of the catalog in the language of the app, or else in that of the cards.
- `lib/features/groups/new_group_dialog.dart` — "Empty group", "Ready-to-use group" or "Import a group".
- `lib/features/groups/ready_groups_screen.dart` — "Ready-to-use groups": the language of the cards, then the choice of a theme.
- `lib/features/groups/ready_group_sheet.dart` — the choice of a variant, and the preview of the group.

## Technical details

The name of a group is built from the texts of the catalog in the language of its cards, not in that of the app, which is how a French group gets a French name in an English app. These texts are in the catalog file rather than in `lib/l10n/`, since a language of the cards need not be a language of the app.

The order folds the accents through a table of the Latin letters met in the catalog. A letter outside the table is compared as it is, which would put it after "z": a theme in a language with other letters needs them added to the table.
