import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../domain/cards/card_search_index.dart';
import '../../domain/cards/flashcard.dart';
import '../clock.dart';
import '../scheduling/scheduling_providers.dart';
import 'card_service.dart';

final cardServiceProvider = Provider(
  (ref) => CardService(
    cards: ref.watch(cardRepositoryProvider),
    reviewSchedules: ref.watch(reviewScheduleRepositoryProvider),
    settings: ref.watch(notificationSettingsRepositoryProvider),
    images: ref.watch(imageStoreProvider),
    scheduler: ref.watch(reviewSchedulerProvider),
    clock: ref.watch(clockProvider),
    scheduleChangeListener: ref.watch(scheduleChangeListenerProvider),
  ),
);

final cardProvider = StreamProvider.family<Flashcard?, int>(
  (ref, cardId) => ref.watch(cardRepositoryProvider).watchCard(cardId),
);

/// Cards of a group, in creation order.
final groupCardsProvider = StreamProvider.family<List<Flashcard>, int>(
  (ref, groupId) =>
      ref.watch(cardRepositoryProvider).watchCardsOfGroup(groupId),
);

final allCardsProvider = StreamProvider<List<Flashcard>>(
  (ref) => ref.watch(cardRepositoryProvider).watchAll(),
);

/// Every card folded for the search, rebuilt only when the cards change.
/// `null` until the cards are loaded.
final cardSearchIndexProvider = Provider.autoDispose<CardSearchIndex?>((ref) {
  final cards = ref.watch(allCardsProvider).value;
  return cards == null ? null : CardSearchIndex(cards);
});

/// Cards whose front or back contains the searched text, in creation order.
/// Computed at once from the index, so that typing never goes through a
/// loading state; `null` until the cards are loaded.
final cardSearchProvider = Provider.autoDispose
    .family<List<Flashcard>?, String>(
      (ref, text) => ref.watch(cardSearchIndexProvider)?.search(text),
    );
