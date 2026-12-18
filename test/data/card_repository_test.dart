import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';

import '../support/test_database.dart';

void main() {
  late AlambicDatabase database;
  late CardRepository cards;
  late int groupId;

  final now = DateTime(2026, 12, 18, 9);

  setUp(() async {
    database = openTestDatabase();
    cards = CardRepository(database);
    groupId = await GroupRepository(database).create('Capitals', now);
  });

  tearDown(() => database.close());

  var position = 0;
  Future<int> add(String? front, String? back) => cards.insertCard(
    groupId: groupId,
    frontText: front,
    frontImagePath: null,
    backText: back,
    backImagePath: null,
    createdAt: now,
    queuePosition: position++,
  );

  Future<List<String?>> search(String text) async =>
      (await cards.watchSearch(text).first)
          .map((card) => card.backText)
          .toList();

  test('search ignores case and accents in both directions', () async {
    await add('Égypte', 'Le Caire');
    await add('Moldavie', 'Chișinău');
    await add('Pérou', 'Lima');

    expect(await search('egypte'), ['Le Caire']);
    expect(await search('ÉGYPTE'), ['Le Caire']);
    expect(await search('chisinau'), ['Chișinău']);
    expect(await search('Chișinău'), ['Chișinău']);
    expect(await search('perou'), ['Lima']);
  });

  test('search finds a ligature from its letters and back', () async {
    await add('cœur', 'heart');
    await add('oeil', 'eye');

    expect(await search('coeur'), ['heart']);
    expect(await search('œil'), ['eye']);
  });

  test('search reads the front and the back, skipping missing texts', () async {
    await add(null, 'Lima');
    await add('Lima', null);
    await add('Paris', 'France');

    expect(await search('lim'), ['Lima', null]);
  });

  test('search keeps the creation order and stops at the limit', () async {
    for (var index = 0; index < CardRepository.searchLimit + 5; index++) {
      await add('card $index', 'back $index');
    }

    final found = await search('card');
    expect(found, hasLength(CardRepository.searchLimit));
    expect(found.first, 'back 0');
    expect(found.last, 'back ${CardRepository.searchLimit - 1}');
  });
}
