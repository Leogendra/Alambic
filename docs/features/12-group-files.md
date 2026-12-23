# Feature 12 — Group files

Status: implemented (2026-12-23)

## Goal

Let the user give a group to someone else, and receive one, as a single file rather than a text to copy and paste. The file holds the cards of one [group](../lexicon.md#group) in order, with their images, and nothing of how the author learned them.

Out of scope: the progression of the cards, the settings of the group (asked sides, typed answer, end of sequence, hiding of the backs, its distillation), and moving a whole phone to another, which is the backup ([Feature 9](9-backup.md)). Importing never merges into an existing group: it always creates one.

## Implementation overview

### The file

A [group file](../lexicon.md#group-file) is a zip file with two kinds of entries:

- `group.json`: its format name (`alambic-group`), the version of its layout, the name of the group and its cards in order. A card has its `front` and `back` text and the name of its `frontImage` and `backImage`, each possibly empty, but never both of a face.
- `images/`: the image of each face that has one, under the name the card gives it.

The file is named after the group (`Capitals.zip`), without the characters a file name cannot hold.

The order of the cards is the order of the [queue](../lexicon.md#queue) of the group that imports it. The cards already introduced come first, in their creation order, then the cards still waiting, in their queue order. The order in which the distillation introduced the cards is not stored, so the introduced ones follow their creation, which is only close to it when the author had reordered the queue. Acquired cards are exported like the others.

### Export

The settings of a group end with two rows before its deletion ([Feature 4](4-groups.md#group-settings)):

- "Export the group" opens the system save dialog, as the backup does ([Feature 9](9-backup.md#export)), and says "Group exported" once the file is saved;
- "Share the group" opens the share sheet of the phone with the same file, so that it goes to a messaging app or a mail without being saved first.

A face whose image file is gone from the phone is exported with its text alone; a card left with an empty face is not exported.

### Import

"New", in the Groups tab, offers "Import groups" after "Empty group" and "Ready-to-use group" ([Feature 4](4-groups.md#groups-tab)). It opens "Import from", whose first line, "Alambic", names the group files. Every line takes a group file, the packages of Anki and the CSV files alike: the format is told by the content of the picked file, and [Feature 14](14-import-other-apps.md) describes the others. A group file is read and checked completely before anything is created: it must have a layout this version can read, whose cards all have a front and a back, and whose images all exist and can be read. A spinner covers the screen while the file is read, then while the group is created. A refused file says why ("not an Alambic group, an Anki deck or a CSV file", "from a version that this app cannot read", "damaged or incomplete", "too large to import") and nothing is created.

The group is then created with the name of the file, and its page opens. When a group already bears that name, a dialog asks for another, already filled with the first free "name (1)", "name (2)", and asks again while the name is taken. Cancelling it creates nothing.

The imported group is an ordinary group: its cards wait in its queue in the order of the file, it follows the global review schedule of the moment, its back is not hidden and it does not distill. Each image is scaled down as the gallery picker does ([Feature 3](3-cards.md)): one over 1600 px on its longest side is turned the way its EXIF says, scaled down to 1600 px and encoded again, in JPEG at quality 85, or in PNG when it has transparent pixels; an animated one keeps its first frame. An image within 1600 px is kept as it is. Each image is then copied into the image store under a new name, once per face, so that deleting a card never removes the image of another.

## Acceptance criteria

- [x] "Export the group" saves a zip file named after the group, with its cards and their images in order.
- [x] "Share the group" opens the share sheet with the same file.
- [x] The file lists the introduced cards by creation, then the waiting cards in queue order, acquired cards included.
- [x] "New" offers "Import groups"; picking a group file creates the group with its cards waiting in the order of the file, and opens it.
- [x] The imported cards carry no step, no due date and no history.
- [x] A group whose name is taken is not created at once: a dialog asks for the name, starting from "name (1)", and cancelling creates nothing.
- [x] A file that is not a group file, comes from a later layout or is damaged is refused with a message, and nothing is created.
- [x] A zip file over 50 MB, or whose entries add up to over 100 MB once unzipped, is refused with a message, and nothing is created.
- [x] An imported image over 1600 px on its longest side is stored scaled down to 1600 px; a smaller one is stored as it is.
- [x] A file with an image that cannot be read, or of over 50 million pixels, is refused with a message, and nothing is created.
- [x] An import that fails while storing its cards leaves neither the group nor its images.

## Constraints

- A group file is imported if its layout version is the one of this version or an earlier one. A later layout is refused rather than guessed at. A change of the layout raises that version, and the reading of the earlier ones stays.
- An image name inside the file never contains a path, so that a crafted file cannot write outside the image folder. The extension of a stored image comes from its format, not from its name in the file.
- Nothing is written before the whole file has been read and checked.
- The whole file is read into memory, so it is capped twice. A zip file over 50 MB is refused before it is read. The sizes the entries declare are added up before any is read, and refused over 100 MB. The decoder does not inflate an entry past the size it declares, so an entry that declares less than it holds fails as damaged instead of filling the memory. These caps are the ones of a group file: the backup has none, and an Anki package has its own ([Feature 14](14-import-other-apps.md#constraints)).
- An image is refused over 50 million pixels, from its header, before it is decoded: decoding takes 4 bytes per pixel. On a recent phone, scaling down a 50 MP image took 3.3 s and about 100 MB, a 100 MP one 6.5 s and 570 MB. The images are scaled one after the other, in another isolate.

## Test strategy

- The zip layout is tested on its own, without a database: round trip of the name, the order, the texts and the images, a group with no card, and each kind of refused file, including a name with a path, and the size caps: the zip file, the sum of the declared sizes, a zero-filled image, and an entry that declares less than it holds.
- The order of the cards is tested as pure logic.
- Export and import are tested between two real in-memory databases with their own image folders, filled through the services: the order, the absence of progression, the images copied under new names, a missing image file, the free name, a refused file, a file over the size cap, a large image scaled down and stored as a JPEG, an image that cannot be read or has too many pixels, no temporary file left, and a failed insertion that leaves nothing.
- The scaling down is tested on its own, on images made in the test: landscape and portrait, a small image kept byte for byte, transparency kept in PNG, an opaque PNG turned into a JPEG, an animated image, the EXIF orientation, bytes that are not an image and the pixel cap.
- The screens are driven with an in-memory replacement of the system dialogs: the import from "New" (the dialogs captured), the name already taken, a refused file, a file that is too large, and the export rows of the settings.

## File mapping

- `lib/data/group_file/` — zip layout, the refusal of a file, and the system dialogs and share sheet behind an interface.
- `lib/data/images/image_downscaler.dart` — the scaling down of an image, to the bounds of `image_bounds.dart` shared with the gallery picker.
- `lib/app/widgets/busy_dialog.dart` — the spinner while the file is read.
- `lib/domain/groups/group_file_order.dart` — the order of the cards of a file.
- `lib/data/group_import/` — recognition of the format of a picked file, and reading of a group file; the other formats are mapped in [Feature 14](14-import-other-apps.md#file-mapping).
- `lib/application/groups/group_file_service.dart` — export of a group.
- `lib/application/groups/group_import_service.dart` — pick of a file and creation of its groups.
- `lib/features/groups/` — the "Import groups" choice (`new_group_dialog.dart`, `import_from_dialog.dart`, `groups_screen.dart`) and the export rows (`group_settings_screen.dart`).

## Technical details

The share sheet gets the file from memory, with its name given apart, since the plugin writes its own temporary file. No part of an image name from the file reaches the file system: the stored name is new, and its extension comes from the format of the image.
