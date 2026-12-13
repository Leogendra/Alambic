import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/group_file/group_file.dart';
import 'package:alambic/data/group_file/group_file_archive.dart';
import 'package:alambic/data/group_file/invalid_group_file_exception.dart';
import 'package:alambic/data/group_file/invalid_group_file_kind.dart';

void main() {
  const archive = GroupFileArchive();

  Uint8List zipOf(Map<String, List<int>> entries) {
    final zip = Archive();
    for (final MapEntry(:key, :value) in entries.entries) {
      zip.addFile(ArchiveFile.bytes(key, value));
    }
    return Uint8List.fromList(ZipEncoder().encode(zip));
  }

  Uint8List manifestZip(
    Map<String, Object?> manifest, {
    Map<String, List<int>> extra = const {},
  }) => zipOf({
    GroupFileArchive.manifestName: utf8.encode(jsonEncode(manifest)),
    ...extra,
  });

  Map<String, Object?> manifest({
    int formatVersion = 1,
    Object? name = 'Capitals',
    Object? cards = const <Object?>[],
  }) => {
    'format': 'alambic-group',
    'formatVersion': formatVersion,
    'name': name,
    'cards': cards,
  };

  InvalidGroupFileKind kindOf(Uint8List bytes) {
    try {
      archive.decode(bytes);
    } on InvalidGroupFileException catch (error) {
      return error.kind;
    }
    fail('the file was accepted');
  }

  test('the name, the cards in order and the images survive a round trip', () {
    final group = GroupFile(
      name: 'Capitals',
      cards: const [
        GroupFileCard(frontText: 'Peru', backText: 'Lima'),
        GroupFileCard(backText: 'Chile', frontImage: 'flag.png'),
      ],
      images: {
        'flag.png': Uint8List.fromList([1, 2, 3]),
      },
    );

    final decoded = archive.decode(archive.encode(group));

    expect(decoded.name, 'Capitals');
    expect(decoded.cards.map((card) => card.frontText), ['Peru', null]);
    expect(decoded.cards.map((card) => card.backText), ['Lima', 'Chile']);
    expect(decoded.cards.map((card) => card.frontImage), [null, 'flag.png']);
    expect(decoded.images, {
      'flag.png': Uint8List.fromList([1, 2, 3]),
    });
  });

  test('a group with no card is a valid file', () {
    final decoded = archive.decode(
      archive.encode(const GroupFile(name: 'Empty', cards: [])),
    );
    expect(decoded.cards, isEmpty);
  });

  test('a file that is not a zip is not a group', () {
    expect(
      kindOf(Uint8List.fromList([1, 2, 3])),
      InvalidGroupFileKind.notAGroupFile,
    );
  });

  test('a zip without group.json is not a group', () {
    expect(
      kindOf(zipOf({'other.txt': utf8.encode('hello')})),
      InvalidGroupFileKind.notAGroupFile,
    );
  });

  test('a backup of the whole app is not a group', () {
    expect(
      kindOf(manifestZip({...manifest(), 'format': 'alambic-backup'})),
      InvalidGroupFileKind.notAGroupFile,
    );
  });

  test('a group.json that is not JSON is damaged', () {
    expect(
      kindOf(zipOf({GroupFileArchive.manifestName: utf8.encode('{nope')})),
      InvalidGroupFileKind.corrupted,
    );
  });

  test('a later format is refused as another version', () {
    expect(
      kindOf(manifestZip(manifest(formatVersion: 2))),
      InvalidGroupFileKind.incompatibleVersion,
    );
  });

  test('a missing name or missing cards are damaged', () {
    expect(
      kindOf(manifestZip(manifest(name: ' '))),
      InvalidGroupFileKind.corrupted,
    );
    expect(
      kindOf(manifestZip(manifest(name: 3))),
      InvalidGroupFileKind.corrupted,
    );
    expect(
      kindOf(manifestZip(manifest(cards: 'nope'))),
      InvalidGroupFileKind.corrupted,
    );
  });

  test('a card that is not an object or with a wrong field is damaged', () {
    expect(
      kindOf(manifestZip(manifest(cards: ['x']))),
      InvalidGroupFileKind.corrupted,
    );
    expect(
      kindOf(
        manifestZip(
          manifest(
            cards: [
              {'front': 1, 'back': 'Lima'},
            ],
          ),
        ),
      ),
      InvalidGroupFileKind.corrupted,
    );
  });

  test('a card with an empty face is damaged', () {
    expect(
      kindOf(
        manifestZip(
          manifest(
            cards: [
              {'front': 'Peru', 'back': '  '},
            ],
          ),
        ),
      ),
      InvalidGroupFileKind.corrupted,
    );
  });

  test('a card that refers to a missing image is damaged', () {
    expect(
      kindOf(
        manifestZip(
          manifest(
            cards: [
              {'front': 'Peru', 'back': 'Lima', 'frontImage': 'gone.png'},
            ],
          ),
        ),
      ),
      InvalidGroupFileKind.corrupted,
    );
  });

  test('an image with a path in its name is refused', () {
    for (final name in ['images/../evil.png', 'images/sub/evil.png']) {
      expect(
        kindOf(
          manifestZip(
            manifest(),
            extra: {
              name: [1],
            },
          ),
        ),
        InvalidGroupFileKind.corrupted,
        reason: name,
      );
    }
  });
}
