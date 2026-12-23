import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:alambic/data/group_file/invalid_group_file_exception.dart';
import 'package:alambic/data/group_file/invalid_group_file_kind.dart';
import 'package:alambic/data/group_import/anki/anki_limits.dart';
import 'package:alambic/data/group_import/anki/anki_package.dart';
import 'package:alambic/data/images/image_downscaler.dart';

import '../../../support/test_images.dart';

/// Reads real packages, made by the official Anki library
/// (`test/support/fixtures/anki/make_fixture.py`).
void main() {
  /// The entries of the fixture, by name.
  Map<String, Uint8List> readEntries() {
    final archive = ZipDecoder().decodeBytes(
      File('test/support/fixtures/anki/decks.apkg').readAsBytesSync(),
    );
    return {for (final file in archive.files) file.name: file.readBytes()!};
  }

  /// Writes [entries] as a package, alone in a temporary folder.
  File write(Map<String, Uint8List> entries) {
    final archive = Archive();
    for (final MapEntry(key: name, value: bytes) in entries.entries) {
      archive.addFile(ArchiveFile.bytes(name, bytes));
    }
    final folder = Directory.systemTemp.createTempSync('alambic_anki_');
    addTearDown(() {
      if (folder.existsSync()) {
        folder.deleteSync(recursive: true);
      }
    });
    return File(p.join(folder.path, 'picked'))
      ..writeAsBytesSync(ZipEncoder().encode(archive));
  }

  Future<AnkiPackage> open(
    Map<String, Uint8List> entries, {
    AnkiLimits limits = const AnkiLimits(),
  }) =>
      AnkiPackage.open(write(entries), const ImageDownscaler(), limits: limits);

  Future<void> expectRefused(
    Map<String, Uint8List> entries,
    InvalidGroupFileKind kind, {
    AnkiLimits limits = const AnkiLimits(),
  }) => expectLater(
    open(entries, limits: limits),
    throwsA(
      isA<InvalidGroupFileException>().having(
        (error) => error.kind,
        'kind',
        kind,
      ),
    ),
  );

  /// The fixture once [change] is applied to its collection.
  Map<String, Uint8List> edited(void Function(Database collection) change) {
    final entries = readEntries();
    final folder = Directory.systemTemp.createTempSync('alambic_anki_');
    final file = File(p.join(folder.path, 'collection.db'))
      ..writeAsBytesSync(
        ZstdDecoder().decodeBytes(entries['collection.anki21b']!),
      );
    final collection = sqlite3.open(file.path);
    change(collection);
    collection.close();
    entries['collection.anki21b'] = ZstdEncoder().encodeBytes(
      file.readAsBytesSync(),
    );
    folder.deleteSync(recursive: true);
    return entries;
  }

  test(
    'gives a group per deck that has cards, named after its levels',
    () async {
      final package = await open(readEntries());

      expect(
        package.groups.map(
          (group) => (group.name, group.cards.length, group.skippedCards),
        ),
        [
          ('Anatomy', 0, 1),
          ('History', 3, 0),
          ('Lang / Spanish', 5, 1),
          ('Lang / Spanish / Verbs', 1, 0),
        ],
      );
    },
  );

  test('gives the cards in the order of the notes', () async {
    final package = await open(readEntries());

    expect(
      package.groups[1].cards.map((card) => (card.frontText, card.backText)),
      [
        ('[...] is in France', 'Paris is in France\nextra'),
        ('Paris is in [country]', 'Paris is in France\nextra'),
        ('1789', 'Revolution'),
      ],
    );
    expect(
      package.groups[2].cards.map(
        (card) =>
            (card.frontText, card.frontImage, card.backText, card.backImage),
      ),
      [
        ('hola\nx & y', null, 'hello', null),
        ('', 'red dot.png', 'red', null),
        ('wide', null, '', 'wide.png'),
        ('broken', null, 'text', 'broken.png'),
        ('lost', null, '', 'broken.png'),
      ],
    );
  });

  test('stores the images asked for, but one that cannot be read', () async {
    final package = await open(readEntries());
    final store = openTestImageStore();

    await package.prepareImages({'red dot.png', 'broken.png'});

    final name = await package.storeImage('red dot.png', store);
    expect(name, endsWith('.png'));
    final image = img.decodePng((await store.read(name!))!)!;
    expect((image.width, image.height), (4, 4));
    expect(await package.storeImage('broken.png', store), isNull);
  });

  test('a card studied through a filtered deck stays in its own', () async {
    final package = await open(
      edited(
        (collection) =>
            collection.execute('UPDATE cards SET odid = did, did = 1'),
      ),
    );

    expect(package.groups.map((group) => group.name), [
      'Anatomy',
      'History',
      'Lang / Spanish',
      'Lang / Spanish / Verbs',
    ]);
  });

  test('a package without media is read, its images left out', () async {
    final package = await open(readEntries()..remove('media'));

    expect(package.groups[2].cards.map((card) => card.frontText), [
      'hola\nx & y',
      'broken',
    ]);
    expect(package.groups[2].skippedCards, 4);
  });

  test('a package without any card to import is refused', () async {
    await expectRefused(
      edited((collection) => collection.execute('DELETE FROM cards')),
      InvalidGroupFileKind.noCard,
    );
  });

  test('a layout earlier or later than the current one is refused', () async {
    final collection = readEntries()['collection.anki2']!;

    for (final entries in [
      readEntries()..['meta'] = Uint8List.fromList([0x08, 4]),
      {
        'meta': Uint8List.fromList([0x08, 2]),
        'collection.anki21': collection,
        'collection.anki2': collection,
      },
      {'collection.anki2': collection},
    ]) {
      await expectRefused(entries, InvalidGroupFileKind.incompatibleVersion);
    }
  });

  test('a damaged package is refused', () async {
    final noise = Uint8List.fromList(List.generate(5000, (byte) => byte % 251));
    final cut = readEntries()['collection.anki21b']!;

    for (final entries in [
      readEntries()..['collection.anki21b'] = noise,
      readEntries()
        ..['collection.anki21b'] = Uint8List.sublistView(cut, 0, 3000),
      readEntries()..['media'] = noise,
      readEntries()..remove('collection.anki21b'),
      edited((collection) => collection.execute('DROP TABLE notes')),
    ]) {
      await expectRefused(entries, InvalidGroupFileKind.corrupted);
    }
  });

  test('a package too large once inflated is refused', () async {
    for (final limits in const [
      AnkiLimits(collectionBytes: 10000),
      AnkiLimits(mediaListBytes: 10),
    ]) {
      await expectRefused(
        readEntries(),
        InvalidGroupFileKind.tooLarge,
        limits: limits,
      );
    }
  });

  test('an image too large once inflated is left out', () async {
    final package = await open(
      readEntries(),
      limits: const AnkiLimits(imageBytes: 60),
    );

    await package.prepareImages({'red dot.png'});

    expect(
      await package.storeImage('red dot.png', openTestImageStore()),
      isNull,
    );
  });
}
