# Feature 14: Import from other apps

Status: implemented (2026-12-23)

## Goal

Let a user who comes from another flashcard app bring their cards with them, instead of typing them again. The app reads the [Anki packages](../lexicon.md#anki-package) that Anki and AnkiDroid export, in their current layout, and creates one [group](../lexicon.md#group) per [deck](../lexicon.md#deck). It also reads a CSV file, which many other apps and every spreadsheet can write, as one group.

Out of scope: the packages in an older layout of Anki; the Excel files and the own formats of the other apps, whose cards have to be saved as CSV first; the text exports of Anki, whose packages say more; the progression made in the other app, since an Anki interval says nothing of a [step](../lexicon.md#step) of a review schedule; the sounds; the formatting of the texts; the cards that hide areas of an image (Image Occlusion); opening a package from another app rather than from Alambic. Importing never merges into an existing group.

## Implementation overview

"Import groups", under "New" in the Groups tab, first says what can be imported, then takes every format through one picker. The file is recognised by its content, not by its name, and the picker shows every file, since Android knows no type for the Anki ones. A text with at least half of its lines split into columns by a separator is taken for a CSV file: the preview shows what it gives before anything is created. The rest of the flow is the one of a [group file](12-group-files.md#import): a spinner while the file is read, a message that says why a file is refused, and nothing created before the user has chosen.

### Saying what can be imported

"Import from" has three lines, each with the formats or the apps it stands for:

- "Alambic": a group exported or shared, in `.zip`;
- "Anki, AnkiDroid": a deck or a collection, in `.apkg` or `.colpkg`;
- ".csv or .txt file": Flashcards World, Noji, Vaia, Excel and Google Sheets.

The three lines open the same picker, so a file picked from the wrong one is imported all the same. Quizlet is not listed: it gives a text to copy and no file, which the bulk add takes ([Feature 3](3-cards.md#bulk-add)).

An app is named only when its own help says that it exports a format Alambic reads. RemNote is left out because its `.apkg` files may be in an older layout of Anki, and DuoCards because its users report damaged accents. The apps are named without their icons: a name may be quoted to say what the import works with, while an icon needs the agreement of its owner.

### Choosing the groups

A file with a single deck creates its group and opens it, as a group file does. A file with several opens "Import groups", which lists one row per deck that has cards, in alphabetical order. Each row has a checkbox, a name and a number of cards, and all are ticked at first. "Select all" ticks every row, or none once they all are.

A nested deck becomes a group of its own, named after its levels: "Lang::Spanish::Verbs" gives "Lang / Spanish / Verbs", since groups are not nested. A deck that only holds other decks gives no group. The pencil of a row renames the group. A name already used, by a group or by another row, gets the first free number, "Capitals (1)", without a question.

A row says how many cards of the deck cannot be imported ("5 cards · 1 skipped"). A deck without any card to import stays in the list, greyed, so that the user knows what became of it. Once the groups are created, a message gives their number and the number of cards skipped.

### Choosing the columns of a CSV file

Nothing in a CSV file says how it is split, nor which columns hold the faces. "Import a CSV file" shows a guess that the user can correct, and the first three cards it gives:

- "Name" is the name of the file without its extension. When a group already bears it, the import asks for another as for a [group file](12-group-files.md#import).
- "Separator" is a comma, a semicolon, a tab or a vertical bar. The one that gives the same number of columns to the most rows is chosen at first. The comma loses a tie, since it is the one that also punctuates texts.
- "The first line holds titles" is on at first for a file named `.csv`, and off for any other, such as a `.txt` one: spreadsheets usually name their columns, a list typed by hand does not. Once on, that line is no longer a card and names the columns. A `.csv` file without titles needs it switched off, or its first card is left out.
- "Front" and "Back" are the first two columns at first. Each opens the list of the columns with their first text. Choosing the column of the other face swaps the two. The other columns are left out: in an export of Flashcards World, they are the wrong answers of a multiple choice.

Each row makes a card. One whose front or back is empty is skipped and counted, on the screen then after the import; one without any content is not even counted. A cell keeps its line breaks. The texts are taken as they are, HTML included.

The file is read as UTF-8, or as Windows-1252 when it is not valid UTF-8, because Excel still saves its plain "CSV" that way on a Windows in French.

### From an Anki card to a card

An Anki user writes [notes](../lexicon.md#note), and a template decides what each card shows of them. The first two fields of a note are therefore not always the front and the back: many shared decks start with a rank or a picture. The import renders the templates as Anki does, then keeps the text of the result.

- The front is the question.
- The back is what follows the line that Anki templates draw between the question and the answer. Without that line, it is the whole answer, minus the question it repeats.
- A cloze note gives one card per gap. The front shows `[...]`, or the hint of the gap, and the back the full text.
- What Anki asks to type or shows on demand is only written on the back, since it would give the answer away on the front.

Two cards of a note that mirror each other, in the same deck, make one card. A card of Alambic can be asked from either side, through the [asked sides](../lexicon.md#asked-sides) of its group, so keeping both would ask the same thing twice. The screen says so. They do not count as skipped.

The HTML becomes plain text with its line breaks and its lists. An exponent keeps its raised form ("10⁻⁷"), because "10-7" would be another number. Formulas stay as they are written, in LaTeX.

A face takes one image, the first one that the package holds in a format a card can show: JPEG, PNG, GIF, WebP or BMP. An image written in the template rather than in a field is the same on every card, so it is left out as decoration. The images are scaled down like the ones of a [group file](12-group-files.md#import).

A card is skipped, and counted, when one of its faces is left empty, when both faces are the same, or when it hides areas of an image.

### What is created

The groups are ordinary groups, as with a [group file](12-group-files.md#import). The cards wait in the [queue](../lexicon.md#queue) of their group in the order their notes were written. All the chosen groups are created, or none.

## Acceptance criteria

- [x] "Import groups" imports a `.apkg` or a `.colpkg` file, whatever its name.
- [x] A file with several decks lists them, all ticked, with their number of cards; only the ticked ones are created.
- [x] A nested deck is named after its levels, and a group can be renamed before it is created.
- [x] A name already used gets the first free number.
- [x] A file with a single deck creates its group and opens it.
- [x] The front and the back follow the templates of the deck, not the order of the fields.
- [x] A cloze note gives a card per gap, and two cards that mirror each other give one.
- [x] The images are imported, scaled down to 1600 px; one that cannot be read leaves its card with its text, or skips it when it has none.
- [x] The number of cards skipped is shown for each deck, then after the import.
- [x] "Import groups" lists the formats and the apps before the picker opens; leaving that list creates nothing.
- [x] A `.txt` file with a front and a back on each line is imported like a `.csv` one, its first line being a card.
- [x] The first line of a `.csv` file is taken for titles until the user switches it off.
- [x] A CSV file split by a comma, a semicolon, a tab or a vertical bar opens a preview with its separator found, and its first cards.
- [x] The separator, the columns of the front and of the back, the name of the group and whether the first line holds titles can be changed before the import; the preview follows.
- [x] The rows of a CSV file without a front or a back are skipped, and their number is shown.
- [x] A CSV file saved by Excel in Windows-1252 keeps its accents.
- [x] A text without columns is refused as a file that cannot be imported.
- [x] The imported cards carry no step, no due date and no history.
- [x] A damaged package, one in an earlier or later layout, one too large and one without any card to import are refused, each with its message, and nothing is created.
- [x] An import that fails leaves neither a group nor an image, and no import leaves a temporary file.

## Constraints

- Only the current layout of Anki is read. A package in another one, earlier or later, is refused as coming from a version of Anki that the app cannot read, and not as an unknown file.
- A package stays on the disk: only the texts of its cards are held in memory, and its images are read one at a time, once the groups are chosen. The caps follow from this: 1 GB for the file, 300 MB for the inflated collection, 50 MB for the inflated list of the media files and 25 MB for an inflated image. An image over its cap, or over 50 million pixels, counts as unreadable.
- A CSV file is held in memory, so it is refused over 10 MB. One of that size, about 110,000 rows, opens in 0.2 s on a PC. It was not measured on a phone.
- Nothing of a name from the file reaches the file system: the temporary files are named by rank and the stored images get a new name.
- The file is copied to a temporary folder of the app, always the same one. It is emptied after each import and before the next, so that an import cut short by the system leaves nothing for long.
- The groups and their cards are written in one transaction.
- Reading a package of 10,000 cards and creating its group takes about 8 s in a debug build on an emulator. It was not measured on a phone.

## Test strategy

- The conversion is tested as pure logic: the templates and their sections, the filters, the gaps (nested, shared, unclosed), the mirrored cards, and the HTML with its lists, tables, exponents, sounds and broken markup.
- The reader is tested on a real package, written by the official Anki library and versioned with the script that makes it. The damaged, too large, earlier and later packages are made from it in the tests.
- The reading of a CSV file is tested as pure logic: the quoted cells, the separator found in texts that hold other ones, the columns and their titles, the encodings.
- The creation of the groups is tested on an in-memory database: the chosen groups and their names, the queue of each, the images scaled down, the cards skipped, the temporary files and a failure halfway.
- The choice is driven on its screen, down to the database: the boxes, "Select all", a renamed group whose name is taken, and leaving the screen. The preview of a CSV file is driven the same way: another separator, other columns, another name.
- The picker itself, and a package exported by AnkiDroid, are checked on a device.

## File mapping

- `lib/domain/anki/`: from an Anki note to the faces of its cards, in pure Dart.
- `lib/data/group_import/`: the interface of a file to import, the recognition of its format, and the group file behind that interface.
- `lib/data/group_import/anki/`: the Anki package, from the zip file to its groups.
- `lib/data/group_import/csv/`: the CSV file, from its bytes to its group.
- `lib/application/groups/group_import_service.dart`: pick of a file, free names and creation of the groups.
- `lib/features/groups/import_from_dialog.dart`: the formats and the apps that can be imported.
- `lib/features/groups/import_groups_screen.dart`: the choice of the groups.
- `lib/features/groups/import_csv_screen.dart`: the preview of a CSV file and the choice of its columns.
- `test/support/fixtures/anki/`: the package of the tests and the script that makes it.

## Technical details

The layout of the packages and its pitfalls are described in [Anki package](../external/anki-package.md).

Reading a package and extracting its images each run in another isolate, so that the spinner keeps turning. The isolate gives back the texts alone. The images are prepared later, for the chosen groups only: each is scaled down once in the temporary folder, then copied for every face that shows it.

A source of groups (`ImportSource`) hides the format from the rest of the app: it gives its groups, prepares images by name and stores them. Another format is another implementation of it.
