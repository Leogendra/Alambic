import '../../data/group_file/group_file.dart';
import '../../data/group_file/group_files.dart';
import '../../data/group_import/import_source.dart';
import '../../data/group_import/import_source_reader.dart';
import '../../data/images/image_store.dart';
import '../../data/repositories/card_repository.dart';
import '../cards/card_draft.dart';
import '../cards/card_service.dart';
import '../cards/draft_image.dart';
import 'chosen_group.dart';
import 'group_import_report.dart';
import 'group_service.dart';

/// Creates groups from a file: a group exported by Alambic, the decks of
/// another flashcard app, or the rows of a CSV file.
///
/// Importing is done in steps so that the caller can ask which groups to
/// create, and under which names, before creating anything: [pick] reads and
/// checks the file, [import] creates the groups. The caller closes the source
/// once done with it.
class GroupImportService {
  const GroupImportService({
    required this._groups,
    required this._cardRepository,
    required this._cards,
    required this._images,
    required this._reader,
    required this._files,
  });

  final GroupService _groups;
  final CardRepository _cardRepository;
  final CardService _cards;
  final ImageStore _images;
  final ImportSourceReader _reader;
  final GroupFiles _files;

  /// Asks the user for a file, reads it and checks it. Returns `null` when
  /// they cancel.
  ///
  /// Throws an `InvalidGroupFileException` for a file that cannot be
  /// imported.
  Future<ImportSource?> pick() async {
    final picked = await _files.pick();
    return picked == null
        ? null
        : _reader.read(picked.file, fileName: picked.name);
  }

  /// Whether a group already bears [name].
  Future<bool> isNameTaken(String name) async =>
      await _groups.findIdByName(name) != null;

  /// [name] when neither a group nor [reserved] bears it, else the first
  /// "name (1)", "name (2)" that is free.
  Future<String> freeName(
    String name, {
    Set<String> reserved = const {},
  }) async {
    var candidate = name;
    for (
      var number = 1;
      reserved.contains(candidate) || await isNameTaken(candidate);
      number++
    ) {
      candidate = '$name ($number)';
    }
    return candidate;
  }

  /// Every group of [source], in its order, each under a name that is free and
  /// that no other one takes.
  Future<List<ChosenGroup>> proposals(ImportSource source) async {
    final proposals = <ChosenGroup>[];
    final reserved = <String>{};
    for (final group in source.groups) {
      final name = await freeName(group.name, reserved: reserved);
      reserved.add(name);
      proposals.add((group: group, name: name));
    }
    return proposals;
  }

  /// Creates the [chosen] groups of [source] with their cards, pending in
  /// their order; each follows the global review schedule, without the back
  /// nor a distillation. All of them are created, or none: a failure leaves
  /// neither a group nor an image.
  ///
  /// A card left with an empty face by an image that cannot be read is
  /// skipped.
  Future<GroupImportReport> import(
    ImportSource source,
    List<ChosenGroup> chosen,
  ) async {
    final stored = <String>[];
    try {
      final contents = await _storeImages(source, chosen, stored);
      final groupIds = await _cardRepository.transaction(() async {
        final groupIds = <int>[];
        final drafts = <CardDraft>[];
        for (final (index, (group: _, :name)) in chosen.indexed) {
          final groupId = await _groups.create(name);
          groupIds.add(groupId);
          drafts.addAll([
            for (final content in contents[index]) content.draftIn(groupId),
          ]);
        }
        await _cards.createAll(drafts);
        return groupIds;
      });
      var skippedCards = 0;
      for (final (index, (:group, name: _)) in chosen.indexed) {
        final lostCards = group.cards.length - contents[index].length;
        skippedCards += group.skippedCards + lostCards;
      }
      return GroupImportReport(groupIds: groupIds, skippedCards: skippedCards);
    } on Object {
      for (final image in stored) {
        await _images.delete(image);
      }
      rethrow;
    }
  }

  /// The cards of each chosen group with their images in the image store,
  /// whose names are added to [stored] as they get there.
  ///
  /// Each face gets its own copy of its image, so that deleting a card never
  /// takes the image of another.
  Future<List<List<_CardContent>>> _storeImages(
    ImportSource source,
    List<ChosenGroup> chosen,
    List<String> stored,
  ) async {
    await source.prepareImages({
      for (final (:group, name: _) in chosen)
        for (final card in group.cards) ...[?card.frontImage, ?card.backImage],
    });

    Future<StoredImage?> store(String? name) async {
      final storedName = name == null
          ? null
          : await source.storeImage(name, _images);
      if (storedName == null) {
        return null;
      }
      stored.add(storedName);
      return StoredImage(storedName);
    }

    return [
      for (final (:group, name: _) in chosen)
        [
          for (final card in group.cards)
            ?_CardContent.of(
              card,
              frontImage: await store(card.frontImage),
              backImage: await store(card.backImage),
            ),
        ],
    ];
  }
}

/// A card whose images are stored, before its group exists.
class _CardContent {
  const _CardContent._(this._card, this._frontImage, this._backImage);

  /// `null` when [card] is left with an empty face by an image that could not
  /// be stored.
  static _CardContent? of(
    GroupFileCard card, {
    required StoredImage? frontImage,
    required StoredImage? backImage,
  }) {
    bool isLost(String? text, String? image, StoredImage? stored) =>
        image != null && stored == null && (text ?? '').trim().isEmpty;

    return isLost(card.frontText, card.frontImage, frontImage) ||
            isLost(card.backText, card.backImage, backImage)
        ? null
        : _CardContent._(card, frontImage, backImage);
  }

  final GroupFileCard _card;
  final StoredImage? _frontImage;
  final StoredImage? _backImage;

  CardDraft draftIn(int groupId) => CardDraft(
    frontText: _card.frontText ?? '',
    backText: _card.backText ?? '',
    frontImage: _frontImage,
    backImage: _backImage,
    groupId: groupId,
  );
}
