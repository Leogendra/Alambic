# External: Anki package

The file that Anki and AnkiDroid export, read by [Feature 14](../features/14-import-other-apps.md). Anki does not publish a specification of it. What follows was checked on files written by the official `anki` 26.11 library and on an export of AnkiDroid 2.25.3, the last time on 2026-12-23.

The code of Anki is under the AGPL: the reader is written from these facts, and no code is copied from it.

## The zip file

`.apkg` (some decks) and `.colpkg` (the whole collection) have the same layout, a zip file that holds:

- `meta`: a protobuf message whose field 1 is the version of the layout, 3 for the current one;
- `collection.anki21b`: the collection, a SQLite database;
- `media`: the list of the media files, a protobuf message whose field 1 is repeated, one message per file. Field 1 of that message is the name of the file, and its rank is the name of the entry in the zip;
- the media files, named `0`, `1`, `2`, and so on;
- `collection.anki2`: a collection with a single card, which asks the user of an older app to update. It holds nothing to import.

The collection, `media` and each media file are compressed with zstd, inside the zip.

### Older layouts

Two older layouts exist, and Alambic refuses both. One has version 2 in `meta` and its collection in `collection.anki21`. The oldest has no `meta`, and its collection is in `collection.anki2`. Since every layout has a `collection.anki2`, its presence tells an Anki package from another zip file, but not which layout it is.

Anki 26.11 and AnkiDroid write the current layout unless the user ticks "Support older Anki versions" in the export dialog. Some other tools still write the oldest one, such as the `genanki` library. Such a file has to be imported into Anki, then exported again.

## The collection

- `decks.name` holds the levels of a deck, separated by `\x1f`.
- `notetypes`, `fields` and `templates` describe the note types. `templates.config` is a protobuf message: field 1 is the question, field 2 the answer. Field 1 of `notetypes.config` is 1 for a cloze type.
- `notes.flds` holds the fields of the note, as HTML, joined by `\x1f`. `notes.mid` is its note type.
- `cards.ord` is the rank of the template of the card. For a cloze type it is the number of the gap minus 1.
- `cards.did` is the deck of the card. While the card is in a filtered deck, `cards.odid` is its own deck, and is 0 otherwise.

## Pitfalls

- Some tables declare a `unicase` collation that SQLite does not know. Without it, reading `fields` fails with "no query solution", and sorting `decks` by name fails with "no such collation sequence". The reader registers one before any query.
- The decoders of `archive` swallow the errors by default and return what they could read. `throwOnError: true` is needed for a damaged zstd file to be noticed.
- `{{type:Field}}` and `{{hint:Field}}` show nothing of the field on the question side in Anki. Rendering them as text there would give the answer away.
- Image Occlusion notes are cloze notes whose gaps start with `image-occlusion:`. Their gaps are areas of an image, not words.
