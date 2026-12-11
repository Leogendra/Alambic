import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/groups/sample_group_service.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/distillation_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/preset_repository.dart';
import 'package:alambic/data/samples/sample_edition.dart';
import 'package:alambic/data/samples/sample_part.dart';
import 'package:alambic/data/samples/sample_theme.dart';
import 'package:alambic/domain/cards/bulk/bulk_card_parser.dart';
import 'package:alambic/domain/groups/asked_sides.dart';

import '../support/fixed_clock.dart';
import '../support/sample_data.dart';
import '../support/test_database.dart';
import '../support/test_sample_catalog.dart';

void main() {
  late AlambicDatabase database;
  late SampleGroupService samples;

  Future<String> readPart(
    SampleTheme theme,
    SamplePart part,
    String languageCode,
  ) => File(theme.assetFor(part, languageCode)).readAsString();

  final capitalsTheme = testSampleCatalog.theme('capitals');

  SamplePart region(String id) =>
      capitalsTheme.variants.singleWhere((variant) => variant.id == id);

  SampleEdition capitals(String variantId, String languageCode) => (
    theme: capitalsTheme,
    variant: region(variantId),
    languageCode: languageCode,
  );

  setUp(() {
    database = openTestDatabase();
    final services = SampleServices(database, FixedClock(sampleNow));
    samples = SampleGroupService(
      groups: services.groups,
      cards: services.cards,
      loadPart: readPart,
    );
  });

  tearDown(() => database.close());

  group('catalog', () {
    test('every part of every theme is read without error, in each of its '
        'languages', () async {
      for (final theme in testSampleCatalog.themes) {
        for (final languageCode in theme.languageCodes) {
          for (final part in theme.parts) {
            final result = BulkCardParser.parse(
              await readPart(theme, part, languageCode),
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
        for (final theme in testSampleCatalog.themes) {
          for (final variant in theme.variants) {
            final counts = {
              for (final languageCode in theme.languageCodes)
                languageCode: (await samples.cards((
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
    final drafts = await SampleGroupService(
      groups: services.groups,
      cards: services.cards,
      loadPart: (theme, part, languageCode) async => texts[part.id] ?? '',
    ).cards(capitals('world', 'fr'));
    expect([
      for (final draft in drafts) '${draft.front};${draft.back}',
    ], unorderedEquals(['Avocat;Lawyer', 'Avocat;Avocado', 'Caire;Cairo']));
  });

  test('reads the capitals of the world from every region, in alphabetical '
      'order whatever the accents', () async {
    final english = await samples.cards(capitals('world', 'en'));
    expect(english, hasLength(197));
    expect((english.first.front, english.first.back), ('Afghanistan', 'Kabul'));
    expect((english.last.front, english.last.back), ('Zimbabwe', 'Harare'));

    final french = await samples.cards(capitals('world', 'fr'));
    expect(french, hasLength(197));
    expect((french.first.front, french.first.back), ('Afghanistan', 'Kaboul'));
    expect((french.last.front, french.last.back), ('Zimbabwé', 'Hararé'));
    expect(
      french.map((card) => card.front),
      containsAllInOrder(['Danemark', 'Égypte', 'Espagne']),
    );
  });

  test('reads the capitals of one region alone', () async {
    final europe = await samples.cards(capitals('europe', 'fr'));
    expect(europe, hasLength(45));
    expect((europe.first.front, europe.first.back), ('Albanie', 'Tirana'));
    expect(europe.map((card) => card.front), isNot(contains('Turquie')));
  });

  test('places the countries across two continents as the United Nations '
      'do', () async {
    const expected = {
      'Russia': 'europe',
      'Kosovo': 'europe',
      'Türkiye': 'asia',
      'Cyprus': 'asia',
      'Georgia': 'asia',
      'Armenia': 'asia',
      'Azerbaijan': 'asia',
      'Kazakhstan': 'asia',
      'Egypt': 'africa',
      'Cook Islands': 'oceania',
      'Niue': 'oceania',
    };
    final regionOf = {
      for (final region in capitalsTheme.parts)
        for (final card in await samples.cards(capitals(region.id, 'en')))
          card.front: region.id,
    };
    for (final MapEntry(key: country, value: region) in expected.entries) {
      expect(regionOf[country], region, reason: country);
    }
  });

  test('creates the group with its cards pending in order, on the global '
      'preset, without the back nor a distillation', () async {
    final groupId = await samples.createOrFind(
      capitals('world', 'en'),
      name: 'Capitals · World',
    );
    final group = await GroupRepository(database).watchById(groupId).first;
    expect(group!.name, 'Capitals · World');
    expect(
      group.presetId,
      (await PresetRepository(database).loadCatalog()).globalPresetId,
    );
    expect(group.askedSides, AskedSides.front);
    expect(await DistillationRepository(database).getAll(), isEmpty);
    final cards = await CardRepository(database).getCardsOfGroup(groupId)
      ..sort((a, b) => a.queuePosition!.compareTo(b.queuePosition!));
    expect(cards, hasLength(197));
    expect(cards.every((card) => card.isPending), isTrue);
    expect(cards.first.frontText, 'Afghanistan');
    expect(cards.last.frontText, 'Zimbabwe');
  });

  test('creates the cards of a region in French', () async {
    final groupId = await samples.createOrFind(
      capitals('europe', 'fr'),
      name: 'Capitales · Europe',
    );
    final cards = await CardRepository(database).getCardsOfGroup(groupId);
    expect(cards, hasLength(45));
    final france = cards.singleWhere((card) => card.frontText == 'France');
    expect(france.backText, 'Paris');
    final germany = cards.singleWhere((card) => card.frontText == 'Allemagne');
    expect(germany.backText, 'Berlin');
  });

  test('returns the group already named so, without adding any card', () async {
    final edition = capitals('world', 'en');
    final first = await samples.createOrFind(edition, name: 'Capitals · World');
    final second = await samples.createOrFind(
      edition,
      name: 'Capitals · World',
    );
    expect(second, first);
    expect(await GroupRepository(database).watchAll().first, hasLength(1));
    expect(
      await CardRepository(database).getCardsOfGroup(first),
      hasLength(197),
    );
  });
}
