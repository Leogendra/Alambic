import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:alambic/application/cards/card_draft.dart';
import 'package:alambic/application/cards/draft_image.dart';
import 'package:alambic/application/groups/group_file_service.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/group_file/group_file.dart';
import 'package:alambic/data/group_file/group_file_archive.dart';
import 'package:alambic/data/group_file/invalid_group_file_exception.dart';
import 'package:alambic/data/group_file/invalid_group_file_kind.dart';
import 'package:alambic/data/images/image_downscaler.dart';
import 'package:alambic/data/images/image_store.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/domain/reviews/review_outcome.dart';
import 'package:alambic/domain/reviews/review_source.dart';

import '../support/fake_group_files.dart';
import '../support/fixed_clock.dart';
import '../support/sample_data.dart';
import '../support/test_database.dart';
import '../support/test_images.dart';

/// A device: its database, its images and the service over them.
class Device {
  Device(
    FakeGroupFiles files, {
    GroupFileArchive archive = const GroupFileArchive(),
    ImageDownscaler downscaler = const ImageDownscaler(),
  }) : database = openTestDatabase(),
       images = openTestImageStore() {
    services = SampleServices(database, FixedClock(sampleNow), images: images);
    groupFiles = GroupFileService(
      groups: services.groups,
      groupRepository: GroupRepository(database),
      cardRepository: CardRepository(database),
      cards: services.cards,
      images: images,
      archive: archive,
      downscaler: downscaler,
      files: files,
    );
  }

  final AlambicDatabase database;
  final ImageStore images;
  late final SampleServices services;
  late final GroupFileService groupFiles;

  Future<int> groupId(String name) async =>
      (await services.groups.findIdByName(name))!;

  Future<List<String>> fronts(int groupId) async => [
    for (final card in await CardRepository(database).getCardsOfGroup(groupId))
      card.frontText ?? '',
  ];
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeGroupFiles drive;
  late Device source;
  late Device target;

  setUp(() {
    drive = FakeGroupFiles();
    source = Device(drive);
    target = Device(drive);
  });

  tearDown(() async {
    await source.database.close();
    await target.database.close();
  });

  Future<int> fillSource() async {
    final capitals = await seedSampleData(source.services);
    await source.services.cards.create(
      CardDraft(
        frontText: '',
        backText: 'Peru',
        frontImage: const PickedImage('test/support/fixtures/flag.png'),
        groupId: capitals,
      ),
    );
    return capitals;
  }

  /// Saves the group on the source, then reads the file on the target.
  Future<GroupFile> carry(int groupId) async {
    await source.groupFiles.save(groupId);
    drive.picked = drive.saved;
    return (await target.groupFiles.pick())!;
  }

  test('the file is named after the group, without forbidden characters', () {
    expect(GroupFileService.fileName('Capitals'), 'Capitals.zip');
    expect(GroupFileService.fileName('A/B: "C"?'), 'A B C.zip');
    expect(GroupFileService.fileName('  '), 'group.zip');
  });

  test('saving then importing makes a group of the same cards', () async {
    final capitals = await fillSource();

    final file = await carry(capitals);
    final groupId = await target.groupFiles.import(file, name: file.name);

    expect(drive.savedName, 'Capitals.zip');
    expect(await target.fronts(groupId), [
      'Mongolia',
      'Peru',
      'Laos',
      'Myanmar',
      '',
    ]);
  });

  test('the imported cards wait in the queue, with no progression', () async {
    final capitals = await fillSource();
    final cards = await CardRepository(source.database)
        .getCardsOfGroup(capitals);
    await source.services.reviews.answer(
      cards.first.id,
      ReviewOutcome.correct,
      source: ReviewSource.session,
    );

    final file = await carry(capitals);
    final groupId = await target.groupFiles.import(file, name: file.name);

    final imported = await CardRepository(target.database)
        .getCardsOfGroup(groupId);
    expect(imported.every((card) => card.isPending), isTrue);
    expect(imported.every((card) => card.dueAt == null), isTrue);
    expect(imported.map((card) => card.queuePosition), [0, 1, 2, 3, 4]);
  });

  test('the file lists the introduced cards then the queue', () async {
    final capitals = await seedSampleData(source.services);
    await source.services.card('Kenya', 'Nairobi', groupId: capitals);
    await source.services.card('Chile', 'Santiago', groupId: capitals);

    final file = await carry(capitals);

    expect(file.cards.map((card) => card.frontText), [
      'Mongolia',
      'Peru',
      'Laos',
      'Myanmar',
      'Kenya',
      'Chile',
    ]);
  });

  test('the images are copied under new names, one per face', () async {
    final capitals = await fillSource();
    final file = await carry(capitals);

    final groupId = await target.groupFiles.import(file, name: file.name);

    final imageName = (await CardRepository(
      target.database,
    ).getCardsOfGroup(groupId)).last.frontImagePath!;
    expect(imageName, isNot(file.cards.last.frontImage));
    expect(
      await target.images.read(imageName),
      await File('test/support/fixtures/flag.png').readAsBytes(),
    );
    expect((await target.images.readAll()).length, 1);
  });

  test('a large image is scaled down and stored under the extension of '
      'its new format', () async {
    drive.picked = const GroupFileArchive().encode(
      GroupFile(
        name: 'Photos',
        cards: const [GroupFileCard(frontImage: 'photo.png', backText: 'x')],
        images: {
          'photo.png': img.encodePng(img.Image(width: 3200, height: 2000)),
        },
      ),
    );

    final file = (await target.groupFiles.pick())!;
    final groupId = await target.groupFiles.import(file, name: file.name);

    final imageName = (await CardRepository(
      target.database,
    ).getCardsOfGroup(groupId)).single.frontImagePath!;
    expect(imageName, endsWith('.jpg'));
    final stored = img.decodeImage((await target.images.read(imageName))!)!;
    expect((stored.width, stored.height), (1600, 1000));
  });

  test('a file with an image of too many pixels creates nothing', () async {
    final capped = Device(
      drive,
      downscaler: const ImageDownscaler(maxPixels: 100 * 100 - 1),
    );
    addTearDown(capped.database.close);
    drive.picked = const GroupFileArchive().encode(
      GroupFile(
        name: 'Huge',
        cards: const [GroupFileCard(frontImage: 'photo.png', backText: 'x')],
        images: {
          'photo.png': img.encodePng(img.Image(width: 100, height: 100)),
        },
      ),
    );

    await expectLater(
      capped.groupFiles.pick(),
      throwsA(
        isA<InvalidGroupFileException>().having(
          (error) => error.kind,
          'kind',
          InvalidGroupFileKind.tooLarge,
        ),
      ),
    );
    expect(await GroupRepository(capped.database).watchAll().first, isEmpty);
  });

  test('a file with an image that cannot be read creates nothing', () async {
    drive.picked = const GroupFileArchive().encode(
      GroupFile(
        name: 'Broken',
        cards: const [GroupFileCard(frontImage: 'photo.png', backText: 'x')],
        images: {
          'photo.png': Uint8List.fromList([1, 2, 3]),
        },
      ),
    );

    await expectLater(
      target.groupFiles.pick(),
      throwsA(
        isA<InvalidGroupFileException>().having(
          (error) => error.kind,
          'kind',
          InvalidGroupFileKind.corrupted,
        ),
      ),
    );
    expect(await GroupRepository(target.database).watchAll().first, isEmpty);
    expect(await target.images.readAll(), isEmpty);
  });

  test('a card whose image file is gone is exported with its text', () async {
    final capitals = await fillSource();
    final card = (await CardRepository(
      source.database,
    ).getCardsOfGroup(capitals)).last;
    await source.images.delete(card.frontImagePath!);

    final file = await carry(capitals);

    expect(file.cards.length, 4);
    expect(file.images, isEmpty);
  });

  test('sharing hands over the same file as saving', () async {
    final capitals = await fillSource();

    await source.groupFiles.share(capitals);
    await source.groupFiles.save(capitals);

    expect(drive.sharedName, 'Capitals.zip');
    expect(drive.shared, drive.saved);
  });

  test('a free name is kept, a taken one gets the first free number', () async {
    await target.services.groups.create('Capitals');
    await target.services.groups.create('Capitals (1)');

    expect(await target.groupFiles.freeName('Spanish'), 'Spanish');
    expect(await target.groupFiles.freeName('Capitals'), 'Capitals (2)');
    expect(await target.groupFiles.isNameTaken('Capitals'), isTrue);
    expect(await target.groupFiles.isNameTaken('Spanish'), isFalse);
  });

  test('a cancelled dialog picks nothing', () async {
    drive.picked = null;
    expect(await target.groupFiles.pick(), isNull);
  });

  test('a refused file creates nothing', () async {
    drive.picked = Uint8List.fromList([1, 2, 3]);

    await expectLater(
      target.groupFiles.pick(),
      throwsA(isA<InvalidGroupFileException>()),
    );
    expect(await GroupRepository(target.database).watchAll().first, isEmpty);
  });

  test('a file over the size cap is refused and creates nothing', () async {
    final capped = Device(
      drive,
      archive: const GroupFileArchive(maxContentBytes: 1000),
    );
    addTearDown(capped.database.close);
    final bomb = const GroupFileArchive().encode(
      GroupFile(
        name: 'Bomb',
        cards: const [GroupFileCard(frontImage: 'zeros.png', backText: 'x')],
        images: {'zeros.png': Uint8List(1024 * 1024)},
      ),
    );
    drive.picked = bomb;

    await expectLater(
      capped.groupFiles.pick(),
      throwsA(
        isA<InvalidGroupFileException>().having(
          (error) => error.kind,
          'kind',
          InvalidGroupFileKind.tooLarge,
        ),
      ),
    );
    expect(await GroupRepository(capped.database).watchAll().first, isEmpty);
  });

  test('a failed import leaves neither the group nor its images', () async {
    const file = GroupFile(
      name: 'Broken',
      cards: [
        GroupFileCard(frontText: 'a', backText: 'b'),
        GroupFileCard(frontText: '', backText: 'b'),
      ],
    );

    await expectLater(
      target.groupFiles.import(file, name: 'Broken'),
      throwsA(isA<ArgumentError>()),
    );

    expect(await GroupRepository(target.database).watchAll().first, isEmpty);
    expect(await target.images.readAll(), isEmpty);
  });

  test('a failed import removes the images it already stored', () async {
    final file = GroupFile(
      name: 'Broken',
      cards: const [
        GroupFileCard(frontImage: 'a.png', backText: 'b'),
        GroupFileCard(frontText: '', backText: 'b'),
      ],
      images: {
        'a.png': Uint8List.fromList([1]),
      },
    );

    await expectLater(
      target.groupFiles.import(file, name: 'Broken'),
      throwsA(isA<ArgumentError>()),
    );

    expect(await target.images.readAll(), isEmpty);
  });
}
