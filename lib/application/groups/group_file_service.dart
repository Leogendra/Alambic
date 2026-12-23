import 'dart:typed_data';

import '../../data/group_file/group_file.dart';
import '../../data/group_file/group_file_archive.dart';
import '../../data/group_file/group_files.dart';
import '../../data/images/image_store.dart';
import '../../data/repositories/card_repository.dart';
import '../../data/repositories/group_repository.dart';
import '../../domain/groups/group_file_order.dart';

/// Exports a group to a zip file, to keep or to give. The file holds the name
/// and the cards of the group in order, with their images, and nothing of
/// their progression.
class GroupFileService {
  const GroupFileService({
    required this._groupRepository,
    required this._cardRepository,
    required this._images,
    required this._archive,
    required this._files,
  });

  final GroupRepository _groupRepository;
  final CardRepository _cardRepository;
  final ImageStore _images;
  final GroupFileArchive _archive;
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
