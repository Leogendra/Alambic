import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:alambic/application/cards/card_draft.dart';
import 'package:alambic/application/cards/draft_image.dart';
import 'package:alambic/application/groups/group_import_report.dart';
import 'package:alambic/data/group_file/group_file.dart';
import 'package:alambic/data/group_file/group_file_archive.dart';
import 'package:alambic/data/group_file/invalid_group_file_exception.dart';
import 'package:alambic/data/group_file/invalid_group_file_kind.dart';
import 'package:alambic/data/group_import/csv/csv_source.dart';
import 'package:alambic/data/group_import/import_source.dart';
import 'package:alambic/data/group_import/imported_group.dart';
import 'package:alambic/data/images/image_downscaler.dart';
import 'package:alambic/domain/reviews/review_outcome.dart';
import 'package:alambic/domain/reviews/review_source.dart';

import '../support/fake_group_files.dart';
import '../support/fake_import_source.dart';
import '../support/import_device.dart';
import '../support/sample_data.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeGroupFiles drive;
  late ImportDevice target;

  setUp(() {
    drive = FakeGroupFiles();
    target = ImportDevice(drive);
  });

  tearDown(() => target.database.close());

  /// Creates every group of [source] on the target, under free names.
  Future<GroupImportReport> importAll(ImportSource source) async =>
      target.imports.import(source, await target.imports.proposals(source));

  /// Expects the pick on [device] to refuse the file for [kind], creating
  /// nothing and leaving no temporary file.
  Future<void> expectRefused(
    ImportDevice device,
    InvalidGroupFileKind kind,
  ) async {
    await expectLater(
      device.imports.pick(),
      throwsA(
        isA<InvalidGroupFileException>().having(
          (error) => error.kind,
          'kind',
          kind,
        ),
      ),
    );
    expect(await device.groupNames(), isEmpty);
    expect(await device.images.readAll(), isEmpty);
    expect(drive.pickedFolder!.existsSync(), isFalse);
  }

  test('a cancelled dialog picks nothing', () async {
    drive.picked = null;

    expect(await target.imports.pick(), isNull);
  });

  test('a free name is kept, a taken one gets the first free number', () async {
    await target.services.groups.create('Capitals');
    await target.services.groups.create('Capitals (1)');

    expect(await target.imports.freeName('Spanish'), 'Spanish');
    expect(await target.imports.freeName('Capitals'), 'Capitals (2)');
    expect(
      await target.imports.freeName('Spanish', reserved: {'Spanish'}),
      'Spanish (1)',
    );
    expect(await target.imports.isNameTaken('Capitals'), isTrue);
    expect(await target.imports.isNameTaken('Spanish'), isFalse);
  });

  group('an Alambic group', () {
    late ImportDevice source;

    setUp(() => source = ImportDevice(drive));

    tearDown(() => source.database.close());

    /// "Capitals" on the source, with a fifth card whose front is an image.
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

    /// Saves the group on the source, then imports the file on the target.
    Future<int> carry(int groupId) async {
      await source.groupFiles.save(groupId);
      drive.picked = drive.saved;
      return (await importAll((await target.imports.pick())!)).groupIds.single;
    }

    /// A group of one card whose front is [image].
    Uint8List fileOf(Uint8List image) => const GroupFileArchive().encode(
      GroupFile(
        name: 'Photos',
        cards: const [GroupFileCard(frontImage: 'photo.png', backText: 'x')],
        images: {'photo.png': image},
      ),
    );

    test('saved then imported, makes a group of the same cards', () async {
      final groupId = await carry(await fillSource());

      expect(drive.savedName, 'Capitals.zip');
      expect(await target.groupNames(), ['Capitals']);
      expect(await target.fronts(groupId), [
        'Mongolia',
        'Peru',
        'Laos',
        'Myanmar',
        '',
      ]);
    });

    test('leaves no temporary file once read', () async {
      await carry(await fillSource());

      expect(drive.pickedFolder!.existsSync(), isFalse);
    });

    test('has its cards wait in the queue, with no progression', () async {
      final capitals = await fillSource();
      await source.services.reviews.answer(
        (await source.cards(capitals)).first.id,
        ReviewOutcome.correct,
        source: ReviewSource.session,
      );

      final imported = await target.cards(await carry(capitals));

      expect(imported.every((card) => card.isPending), isTrue);
      expect(imported.every((card) => card.dueAt == null), isTrue);
      expect(imported.map((card) => card.queuePosition), [0, 1, 2, 3, 4]);
    });

    test('has its images copied under new names, one per face', () async {
      final capitals = await fillSource();
      final original = (await source.cards(capitals)).last.frontImagePath!;

      final imported = await target.cards(await carry(capitals));

      final imageName = imported.last.frontImagePath!;
      expect(imageName, isNot(original));
      expect(
        await target.images.read(imageName),
        await File('test/support/fixtures/flag.png').readAsBytes(),
      );
      expect((await target.images.readAll()).length, 1);
    });

    test('has a large image scaled down and stored under the extension of '
        'its new format', () async {
      drive.picked = fileOf(
        img.encodePng(img.Image(width: 3200, height: 2000)),
      );

      final report = await importAll((await target.imports.pick())!);

      final imageName = (await target.cards(report.groupIds.single))
          .single
          .frontImagePath!;
      expect(imageName, endsWith('.jpg'));
      final stored = img.decodeImage((await target.images.read(imageName))!)!;
      expect((stored.width, stored.height), (1600, 1000));
    });

    test('is refused with an image of too many pixels', () async {
      final capped = ImportDevice(
        drive,
        downscaler: const ImageDownscaler(maxPixels: 100 * 100 - 1),
      );
      addTearDown(capped.database.close);
      drive.picked = fileOf(img.encodePng(img.Image(width: 100, height: 100)));

      await expectRefused(capped, InvalidGroupFileKind.tooLarge);
    });

    test('is refused with an image that cannot be read', () async {
      drive.picked = fileOf(Uint8List.fromList([1, 2, 3]));

      await expectRefused(target, InvalidGroupFileKind.corrupted);
    });

    test('is refused over the cap of the file, or of its content', () async {
      drive.picked = fileOf(Uint8List(1024 * 1024));
      for (final archive in const [
        GroupFileArchive(maxContentBytes: 1000),
        GroupFileArchive(maxFileBytes: 100),
      ]) {
        final capped = ImportDevice(drive, archive: archive);
        addTearDown(capped.database.close);

        await expectRefused(capped, InvalidGroupFileKind.tooLarge);
      }
    });
  });

  group('a file that is no group', () {
    test('is refused when it is not a zip file', () async {
      drive.picked = Uint8List.fromList([1, 2, 3]);

      await expectRefused(target, InvalidGroupFileKind.notAGroupFile);
    });

    test('is refused when it is another zip file', () async {
      drive.picked = Uint8List.fromList(
        ZipEncoder().encode(Archive()..addFile(ArchiveFile.string('a', 'b'))),
      );

      await expectRefused(target, InvalidGroupFileKind.notAGroupFile);
    });
  });

  group('a CSV file', () {
    test('makes a group named after it, in the order of its rows', () async {
      drive
        ..pickedName = 'French words.csv'
        ..picked = utf8.encode(
          'english,french\nhello,bonjour\nno back,\n"yes, sir",oui',
        );

      final source = (await target.imports.pick())!;
      expect(drive.pickedFolder!.existsSync(), isFalse);
      final report = await importAll(source);

      expect(await target.groupNames(), ['French words']);
      expect(report.skippedCards, 1);
      final cards = await target.cards(report.groupIds.single);
      expect(cards.map((card) => (card.frontText, card.backText)), [
        ('hello', 'bonjour'),
        ('yes, sir', 'oui'),
      ]);
      expect(cards.every((card) => card.isPending), isTrue);
    });

    const names = {
      'Words.csv': true,
      'WORDS.CSV': true,
      'Words.txt': false,
      'Words': false,
    };
    for (final MapEntry(key: name, value: hasTitles) in names.entries) {
      test('has ${hasTitles ? '' : 'no '}titles at first when it is named '
          '"$name"', () async {
        drive
          ..pickedName = name
          ..picked = utf8.encode('question 1;réponse 1\nquestion 2;réponse 2');

        final source = (await target.imports.pick())! as CsvSource;

        expect(source.layout.hasTitles, hasTitles);
        expect(source.groups.single.cards, hasLength(hasTitles ? 1 : 2));
      });
    }

    test('is refused when its text has no columns', () async {
      drive.picked = utf8.encode('A note.\nAnother line.');

      await expectRefused(target, InvalidGroupFileKind.notAGroupFile);
    });

    test('is refused when it is too large', () async {
      drive.picked = Uint8List(CsvSource.maxFileBytes + 1)
        ..fillRange(0, CsvSource.maxFileBytes + 1, 0x61);

      await expectRefused(target, InvalidGroupFileKind.tooLarge);
    });
  });

  group('an Anki package', () {
    Future<ImportSource> pick() async {
      drive.picked = await File('test/support/fixtures/anki/decks.apkg')
          .readAsBytes();
      return (await target.imports.pick())!;
    }

    test('makes a group of each chosen deck, under the name given', () async {
      final source = await pick();
      final spanish = source.groups.singleWhere(
        (group) => group.name == 'Lang / Spanish / Verbs',
      );
      final history = source.groups.singleWhere(
        (group) => group.name == 'History',
      );

      final report = await target.imports.import(source, [
        (group: history, name: 'Dates'),
        (group: spanish, name: 'Verbs'),
      ]);

      expect(await target.groupNames(), ['Dates', 'Verbs']);
      expect(await target.fronts(report.groupIds.first), [
        '[...] is in France',
        'Paris is in [country]',
        '1789',
      ]);
      expect(await target.fronts(report.groupIds.last), ['ser']);
      expect(report.skippedCards, 0);
    });

    test('queues the cards of each group from its own start', () async {
      final source = await pick();
      final report = await importAll(source);

      for (final groupId in report.groupIds) {
        final cards = await target.cards(groupId);
        expect(cards.every((card) => card.isPending), isTrue);
        expect(cards.map((card) => card.queuePosition), [
          for (var rank = 0; rank < cards.length; rank++) rank,
        ]);
      }
    });

    test('stores its images scaled down, and skips the cards that only have '
        'one that cannot be read', () async {
      final source = await pick();
      final spanish = source.groups.singleWhere(
        (group) => group.name == 'Lang / Spanish',
      );

      final report = await target.imports.import(source, [
        (group: spanish, name: 'Spanish'),
      ]);

      final cards = await target.cards(report.groupIds.single);
      expect(cards.map((card) => (card.frontText, card.backText)), [
        ('hola\nx & y', 'hello'),
        (null, 'red'),
        ('wide', null),
        ('broken', 'text'),
      ]);
      // "lost" has an image that cannot be read, "drawn" one that no card can
      // show.
      expect(report.skippedCards, 2);
      expect(cards.last.backImagePath, isNull);
      final wide = img.decodeImage(
        (await target.images.read(cards[2].backImagePath!))!,
      )!;
      expect((wide.width, wide.height), (1600, 8));
      expect(await target.images.readAll(), hasLength(2));
    });

    test('leaves no temporary file once closed', () async {
      final source = await pick();
      await importAll(source);
      expect(drive.pickedFolder!.existsSync(), isTrue);

      await source.close();

      expect(drive.pickedFolder!.existsSync(), isFalse);
    });
  });

  test('the groups of a file are proposed under free names, distinct from '
      'one another', () async {
    await target.services.groups.create('History');

    final proposals = await target.imports.proposals(
      FakeImportSource(const [
        ImportedGroup(name: 'History', cards: []),
        ImportedGroup(name: 'Verbs', cards: []),
        ImportedGroup(name: 'Verbs', cards: []),
      ]),
    );

    expect(proposals.map((proposal) => proposal.name), [
      'History (1)',
      'Verbs',
      'Verbs (1)',
    ]);
  });

  test('a failed import leaves neither a group nor an image', () async {
    final source = FakeImportSource(const [
      ImportedGroup(
        name: 'Valid',
        cards: [GroupFileCard(frontImage: 'a.png', backText: 'b')],
      ),
      ImportedGroup(
        name: 'Broken',
        cards: [GroupFileCard(frontText: '', backText: 'b')],
      ),
    ]);

    await expectLater(importAll(source), throwsA(isA<ArgumentError>()));

    expect(await target.groupNames(), isEmpty);
    expect(await target.images.readAll(), isEmpty);
  });
}
