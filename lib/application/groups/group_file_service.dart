import 'dart:typed_data';

import '../../data/group_file/group_file.dart';
import '../../data/group_file/group_file_archive.dart';
import '../../data/group_file/group_files.dart';
import '../../data/group_file/invalid_group_file_exception.dart';
import '../../data/group_file/invalid_group_file_kind.dart';
import '../../data/images/image_downscaler.dart';
import '../../data/images/image_store.dart';
import '../../data/repositories/card_repository.dart';
import '../../data/repositories/group_repository.dart';
import '../../domain/groups/group_file_order.dart';
import '../cards/card_draft.dart';
import '../cards/card_service.dart';
import '../cards/draft_image.dart';
import 'group_service.dart';

/// Exports a group to a zip file, to keep or to give, and creates a group
/// from such a file. The file holds the name and the cards of the group in
/// order, with their images, and nothing of their progression.
///
/// Importing is done in steps so that the caller can ask for another name
/// before creating anything: [pick] reads and checks the file, [import]
/// creates the group.
class GroupFileService {
  const GroupFileService({
    required this._groups,
    required this._groupRepository,
    required this._cardRepository,
    required this._cards,
    required this._images,
    required this._archive,
    required this._downscaler,
    required this._files,
  });

  final GroupService _groups;
  final GroupRepository _groupRepository;
  final CardRepository _cardRepository;
  final CardService _cards;
  final ImageStore _images;
  final GroupFileArchive _archive;
  final ImageDownscaler _downscaler;
  final GroupFiles _files;

  /// Offers the user to save the group. Returns `false` when they cancel.
  Future<bool> save(int groupId) async {
    final (name, bytes) = await _encode(groupId);
    return _files.save(fileName(name), bytes);
  }

  /// Opens the share sheet with the group as a file.
  Future<void> share(int groupId) async {
    final (name, bytes) = await _encode(groupId);
    await _files.share(fileName(name), bytes);
  }

  /// `Capitals.zip`: the name of the group, without what a file name cannot
  /// hold.
  static String fileName(String groupName) {
    final safe = groupName
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return '${safe.isEmpty ? 'group' : safe}.zip';
  }

  /// Asks the user for a group file, checks it and scales its images down as
  /// the gallery picker does. Returns `null` when they cancel.
  ///
  /// Throws an [InvalidGroupFileException] for a file that cannot be
  /// imported, including one with an image that cannot be read or is too
  /// large to decode.
  Future<GroupFile?> pick() async {
    final bytes = await _files.pick();
    if (bytes == null) {
      return null;
    }
    final file = _archive.decode(bytes);
    return GroupFile(
      name: file.name,
      cards: file.cards,
      images: {
        for (final MapEntry(key: name, value: image) in file.images.entries)
          name: await _downscale(name, image),
      },
    );
  }

  Future<Uint8List> _downscale(String name, Uint8List image) async {
    try {
      return await _downscaler.downscale(image);
    } on UnreadableImageException {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.corrupted,
        'the image $name cannot be read',
      );
    } on ImageTooLargeException catch (error) {
      throw InvalidGroupFileException(
        InvalidGroupFileKind.tooLarge,
        'the image $name is ${error.width}x${error.height}',
      );
    }
  }

  /// Whether a group already bears [name].
  Future<bool> isNameTaken(String name) async =>
      await _groups.findIdByName(name) != null;

  /// [name] when it is free, else the first "name (1)", "name (2)" that is.
  Future<String> freeName(String name) async {
    var candidate = name;
    for (var number = 1; await isNameTaken(candidate); number++) {
      candidate = '$name ($number)';
    }
    return candidate;
  }

  /// Creates the group [name] with the cards of [file], pending in their
  /// order; it follows the global review schedule, without the back nor a
  /// distillation. Returns the id of the group. A failure leaves neither the
  /// group nor its images.
  Future<int> import(GroupFile file, {required String name}) async {
    final groupId = await _groups.create(name);
    final stored = <String>[];
    try {
      final drafts = [
        for (final card in file.cards)
          CardDraft(
            frontText: card.frontText ?? '',
            backText: card.backText ?? '',
            frontImage: await _storeImage(file, card.frontImage, stored),
            backImage: await _storeImage(file, card.backImage, stored),
            groupId: groupId,
          ),
      ];
      await _cards.createAll(drafts);
      return groupId;
    } on Object {
      await _groups.delete(groupId);
      for (final image in stored) {
        await _images.delete(image);
      }
      rethrow;
    }
  }

  /// Each face gets its own copy of the image, so that deleting a card never
  /// takes the image of another. The extension is the one of the format of
  /// the image, which a scaled down image may have changed.
  Future<DraftImage?> _storeImage(
    GroupFile file,
    String? name,
    List<String> stored,
  ) async {
    if (name == null) {
      return null;
    }
    final bytes = file.images[name]!;
    final storedName = await _images.addBytes(
      bytes,
      extension: ImageDownscaler.extensionOf(bytes),
    );
    stored.add(storedName);
    return StoredImage(storedName);
  }

  Future<(String, Uint8List)> _encode(int groupId) async {
    final group = (await _groupRepository.find(groupId))!;
    final cards = GroupFileOrder.of(
      await _cardRepository.getCardsOfGroup(groupId),
    );
    final images = <String, Uint8List>{};
    final fileCards = <GroupFileCard>[];
    for (final card in cards) {
      final frontImage = await _readImage(card.frontImagePath, images);
      final backImage = await _readImage(card.backImagePath, images);
      if ((card.front.hasText || frontImage != null) &&
          (card.back.hasText || backImage != null)) {
        fileCards.add(
          GroupFileCard(
            frontText: card.frontText,
            frontImage: frontImage,
            backText: card.backText,
            backImage: backImage,
          ),
        );
      }
    }
    final bytes = _archive.encode(
      GroupFile(name: group.name, cards: fileCards, images: images),
    );
    return (group.name, bytes);
  }

  /// The name of an image once read into [images]; `null` for no image, or
  /// when the file of the image is gone, in which case the face keeps its
  /// text alone, and a card left with an empty face is not exported.
  Future<String?> _readImage(
    String? name,
    Map<String, Uint8List> images,
  ) async {
    if (name == null) {
      return null;
    }
    final bytes = await _images.read(name);
    if (bytes == null) {
      return null;
    }
    images[name] = bytes;
    return name;
  }
}
