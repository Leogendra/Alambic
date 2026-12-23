import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/groups/group_import_service.dart';
import 'package:alambic/application/groups/ready_group_service.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/group_file/group_file.dart';
import 'package:alambic/data/group_file/group_file_archive.dart';
import 'package:alambic/data/group_import/import_source_reader.dart';
import 'package:alambic/data/images/image_downscaler.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/distillation_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/review_schedule_repository.dart';
import 'package:alambic/data/ready_groups/ready_group_edition.dart';
import 'package:alambic/data/ready_groups/ready_group_part.dart';
import 'package:alambic/data/ready_groups/ready_group_theme.dart';
import 'package:alambic/domain/cards/bulk/bulk_card_parser.dart';
import 'package:alambic/domain/groups/asked_sides.dart';

import '../support/fake_group_files.dart';
import '../support/fixed_clock.dart';
import '../support/sample_data.dart';
import '../support/test_database.dart';
import '../support/test_ready_group_catalog.dart';

void main() {
  late AlambicDatabase database;
  late ReadyGroupService readyGroups;

  Future<Uint8List> readPart(
    ReadyGroupTheme theme,
    ReadyGroupPart part,
    String languageCode,
  ) => File(theme.assetFor(part, languageCode)).readAsBytes();

  Future<String> readText(
    ReadyGroupTheme theme,
    ReadyGroupPart part,
    String languageCode,
  ) async => utf8.decode(await readPart(theme, part, languageCode));

  ReadyGroupService readyGroupService(
    SampleServices services,
    Future<Uint8List> Function(ReadyGroupTheme, ReadyGroupPart, String)
    loadPart,
  ) => ReadyGroupService(
    groups: services.groups,
    imports: GroupImportService(
      groups: services.groups,
      cardRepository: CardRepository(services.database),
      cards: services.cards,
      images: services.images,
      reader: const ImportSourceReader(
        archive: GroupFileArchive(),
        downscaler: ImageDownscaler(),
      ),
      files: FakeGroupFiles(),
    ),
    archive: const GroupFileArchive(),
    loadPart: loadPart,
  );

  Future<List<GroupFileCard>> cards(ReadyGroupEdition edition) async =>
      (await readyGroups.load(edition)).cards;

  final capitalsTheme = testReadyGroupCatalog.theme('capitals');

  ReadyGroupPart region(String id) =>
      capitalsTheme.variants.singleWhere((variant) => variant.id == id);

  ReadyGroupEdition capitals(String variantId, String languageCode) => (
    theme: capitalsTheme,
    variant: region(variantId),
    languageCode: languageCode,
  );

  setUp(() {
    database = openTestDatabase();
    final services = SampleServices(database, FixedClock(sampleNow));
    readyGroups = readyGroupService(services, readPart);
  });

  tearDown(() => database.close());

  group('catalog', () {
    test('every part of every theme is read without error, in each of its '
        'languages', () async {
      for (final theme in testReadyGroupCatalog.themes) {
        for (final languageCode in theme.languageCodes) {
          for (final part in theme.parts) {
            if (theme.format != ReadyGroupFormat.text) {
              continue;
            }
            final result = BulkCardParser.parse(
              await readText(theme, part, languageCode),
              BulkCardParser.defaultSeparator,
            );
            final reason = '${theme.id} ${part.id} $languageCode';
            expect(result.errors, isEmpty, reason: reason);
            expect(result.drafts, isNotEmpty, reason: reason);
          }
        }
      }
    });

    test(
      'each variant of a theme has as many cards in every language',
      () async {
        for (final theme in testReadyGroupCatalog.themes) {
          for (final variant in theme.variants) {
            final counts = {
              for (final languageCode in theme.languageCodes)
                languageCode: (await cards((
                  theme: theme,
                  variant: variant,
                  languageCode: languageCode,
                ))).length,
            };
            expect(
              counts.values.toSet(),
              hasLength(1),
              reason: '${theme.id} ${variant.id} $counts',
            );
          }
        }
      },
    );
  });

  test('keeps once in the whole a card written in two parts, and two cards '
      'that only share their front', () async {
    final texts = {
      'africa': 'Avocat;Lawyer\nCaire;Cairo',
      'europe': 'Avocat;Lawyer\nAvocat;Avocado',
    };
    final services = SampleServices(database, FixedClock(sampleNow));
    final drafts = (await readyGroupService(
      services,
      (theme, part, languageCode) async => utf8.encode(texts[part.id] ?? ''),
    ).load(capitals('world', 'fr'))).cards;
    expect([
      for (final draft in drafts) '${draft.frontText};${draft.backText}',
    ], unorderedEquals(['Avocat;Lawyer', 'Avocat;Avocado', 'Caire;Cairo']));
  });

  test('reads the capitals of the world from every region, in alphabetical '
      'order whatever the accents', () async {
    final english = await cards(capitals('world', 'en'));
    expect(english, hasLength(196));
    expect(
      (english.first.frontText, english.first.backText),
      ('Afghanistan', 'Kabul'),
    );
    expect(
      (english.last.frontText, english.last.backText),
      ('Zimbabwe', 'Harare'),
    );

    final french = await cards(capitals('world', 'fr'));
    expect(french, hasLength(196));
    expect(
      (french.first.frontText, french.first.backText),
      ('Afghanistan', 'Kaboul'),
    );
    expect(
      (french.last.frontText, french.last.backText),
      ('Zimbabwé', 'Hararé'),
    );
    expect(
      french.map((card) => card.frontText),
      containsAllInOrder(['Danemark', 'Égypte', 'Espagne']),
    );
  });

  test('reads the capitals of one region alone', () async {
    final europe = await cards(capitals('europe', 'fr'));
    expect(europe, hasLength(46));
    expect(
      (europe.first.frontText, europe.first.backText),
      ('Albanie', 'Tirana'),
    );
    expect(europe.map((card) => card.frontText), isNot(contains('Turquie')));
  });

  test('places the countries across two continents as the United Nations '
      'do, except Cyprus in Europe', () async {
    const expected = {
      'Russia': 'europe',
      'Kosovo': 'europe',
      'Cyprus': 'europe',
      'Türkiye': 'asia',
      'Georgia': 'asia',
      'Armenia': 'asia',
      'Azerbaijan': 'asia',
      'Kazakhstan': 'asia',
      'Palestine': 'asia',
      'Egypt': 'africa',
    };
    final regionOf = {
      for (final region in capitalsTheme.parts)
        for (final card in await cards(capitals(region.id, 'en')))
          card.frontText: region.id,
    };
    for (final MapEntry(key: country, value: region) in expected.entries) {
      expect(regionOf[country], region, reason: country);
    }
  });

  test('creates the group with its cards pending in order, on the global '
      'review schedule, without the back nor a distillation', () async {
    final groupId = await readyGroups.createOrFind(
      capitals('world', 'en'),
      name: 'Capitals · World',
    );
    final group = await GroupRepository(database).watchById(groupId).first;
    expect(group!.name, 'Capitals · World');
    expect(
      group.reviewScheduleId,
      (await ReviewScheduleRepository(
        database,
      ).loadCatalog()).globalReviewScheduleId,
    );
    expect(group.askedSides, AskedSides.front);
    expect(await DistillationRepository(database).getAll(), isEmpty);
    final cards = await CardRepository(database).getCardsOfGroup(groupId)
      ..sort((a, b) => a.queuePosition!.compareTo(b.queuePosition!));
    expect(cards, hasLength(196));
    expect(cards.every((card) => card.isPending), isTrue);
    expect(cards.first.frontText, 'Afghanistan');
    expect(cards.last.frontText, 'Zimbabwe');
  });

  test('creates the cards of a region in French', () async {
    final groupId = await readyGroups.createOrFind(
      capitals('europe', 'fr'),
      name: 'Capitales · Europe',
    );
    final cards = await CardRepository(database).getCardsOfGroup(groupId);
    expect(cards, hasLength(46));
    final france = cards.singleWhere((card) => card.frontText == 'France');
    expect(france.backText, 'Paris');
    final germany = cards.singleWhere((card) => card.frontText == 'Allemagne');
    expect(germany.backText, 'Berlin');
  });

  test('returns the group already named so, without adding any card', () async {
    final edition = capitals('world', 'en');
    final first = await readyGroups.createOrFind(
      edition,
      name: 'Capitals · World',
    );
    final second = await readyGroups.createOrFind(
      edition,
      name: 'Capitals · World',
    );
    expect(second, first);
    expect(await GroupRepository(database).watchAll().first, hasLength(1));
    expect(
      await CardRepository(database).getCardsOfGroup(first),
      hasLength(196),
    );
  });

  group('flags', () {
    final flagsTheme = testReadyGroupCatalog.theme('flags');

    ReadyGroupEdition flags(String variantId, String languageCode) => (
      theme: flagsTheme,
      variant: flagsTheme.variants.singleWhere(
        (variant) => variant.id == variantId,
      ),
      languageCode: languageCode,
    );

    test('gathers the continents in the world, in alphabetical order of the '
        'country, with the same countries as the capitals', () async {
      final world = await readyGroups.load(flags('world', 'en'));
      expect(world.name, 'Flags · World');
      expect(world.cards, hasLength(196));
      expect(world.cards.first.backText, 'Afghanistan');
      expect(world.cards.last.backText, 'Zimbabwe');
      expect(world.cards.every((card) => card.frontText == null), isTrue);
      expect(
        world.cards.every((card) => world.images.containsKey(card.frontImage)),
        isTrue,
      );
      final capitalsWorld = await cards(capitals('world', 'en'));
      expect(
        world.cards.map((card) => card.backText),
        capitalsWorld.map((card) => card.frontText),
      );
    });

    test('creates the cards with their images, in French', () async {
      final groupId = await readyGroups.createOrFind(
        flags('oceania', 'fr'),
        name: 'Drapeaux · Océanie',
      );
      final created = await CardRepository(database).getCardsOfGroup(groupId);
      expect(created, hasLength(14));
      final australia = created.singleWhere(
        (card) => card.backText == 'Australie',
      );
      expect(australia.frontText, isNull);
      expect(australia.frontImagePath, isNotNull);
    });
  });
}
