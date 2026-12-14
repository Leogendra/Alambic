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

  InvalidGroupFileKind kindOf(
    Uint8List bytes, {
    GroupFileArchive reader = archive,
  }) {
    try {
      reader.decode(bytes);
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

  group('size caps', () {
    const megabyte = 1024 * 1024;
    const small = GroupFileArchive(maxContentBytes: megabyte);

    /// A zip whose images declare [size] bytes, whatever they hold.
    Uint8List declaring(Uint8List zip, int size) {
      final patched = Uint8List.fromList(zip);
      final view = ByteData.view(patched.buffer);
      bool isImage(int nameAt, int nameLength) => utf8
          .decode(patched.sublist(nameAt, nameAt + nameLength))
          .startsWith(GroupFileArchive.imagesFolder);
      for (var at = 0; at + 46 <= patched.length; at++) {
        final signature = view.getUint32(at, Endian.little);
        if (signature == 0x04034b50 &&
            isImage(at + 30, view.getUint16(at + 26, Endian.little))) {
          view.setUint32(at + 22, size, Endian.little);
        } else if (signature == 0x02014b50 &&
            isImage(at + 46, view.getUint16(at + 28, Endian.little))) {
          view.setUint32(at + 24, size, Endian.little);
        }
      }
      return patched;
    }

    test('a zip file over the cap is refused before it is opened', () {
      final bytes = manifestZip(manifest());
      expect(
        kindOf(bytes, reader: GroupFileArchive(maxFileBytes: bytes.length - 1)),
        InvalidGroupFileKind.tooLarge,
      );
      expect(
        archive.decode(bytes).name,
        'Capitals',
        reason: 'the default cap lets it through',
      );
    });

    test('a zero-filled image of 2 MB over a 1 MB cap is refused', () {
      final bomb = manifestZip(
        manifest(),
        extra: {'images/zeros.png': Uint8List(2 * megabyte)},
      );

      expect(bomb.length, lessThan(megabyte));
      expect(kindOf(bomb, reader: small), InvalidGroupFileKind.tooLarge);
    });

    test('the sizes of all the entries are added up', () {
      final zip = manifestZip(
        manifest(),
        extra: {
          'images/a.png': Uint8List(600 * 1024),
          'images/b.png': Uint8List(600 * 1024),
        },
      );

      expect(kindOf(zip, reader: small), InvalidGroupFileKind.tooLarge);
    });

    test('entries that fit under the cap are read', () {
      final zip = manifestZip(
        manifest(),
        extra: {'images/a.png': Uint8List(900 * 1024)},
      );

      expect(small.decode(zip).images['a.png'], hasLength(900 * 1024));
    });

    test('an entry that declares less than it holds is not inflated', () {
      final lying = declaring(
        manifestZip(
          manifest(),
          extra: {'images/zeros.png': Uint8List(8 * megabyte)},
        ),
        64,
      );

      expect(kindOf(lying, reader: small), InvalidGroupFileKind.corrupted);
    });
  });
}
