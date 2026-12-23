import 'dart:convert';
import 'dart:typed_data';

import '../../data/group_file/group_file.dart';
import '../../data/group_file/group_file_archive.dart';
import '../../data/group_import/group_file_source.dart';
import '../../data/ready_groups/ready_group_edition.dart';
import '../../data/ready_groups/ready_group_part.dart';
import '../../data/ready_groups/ready_group_theme.dart';
import '../../domain/cards/bulk/bulk_card_parser.dart';
import '../../domain/text/folded_text.dart';
import 'group_import_service.dart';
import 'group_service.dart';

/// Creates the groups of example cards shipped with the app, from "New" in
/// the Groups tab. Such a group is an ordinary group afterwards.
class ReadyGroupService {
  const ReadyGroupService({
    required this._groups,
    required this._imports,
    required this._archive,
    required this._loadPart,
  });

  final GroupService _groups;
  final GroupImportService _imports;
  final GroupFileArchive _archive;

  /// The bytes of the file of a part of a theme in a language.
  final Future<Uint8List> Function(
    ReadyGroupTheme theme,
    ReadyGroupPart part,
    String languageCode,
  )
  _loadPart;

  /// The group of [edition], named in its language, with its cards in their
  /// queue order: the cards of each of its parts, a card written in two parts
  /// kept once, sorted by their text when its theme is alphabetical.
  Future<GroupFile> load(ReadyGroupEdition edition) async {
    final theme = edition.theme;
    final files = await Future.wait([
      for (final part in theme.partsOf(edition.variant))
        _loadPart(
          theme,
          part,
          edition.languageCode,
        ).then((bytes) => _read(theme, bytes)),
    ]);
    final seen = <(String?, String?, String?, String?)>{};
    final cards = [
      for (final file in files)
        for (final card in file.cards)
          if (seen.add((
            card.frontText,
            card.frontImage,
            card.backText,
            card.backImage,
          )))
            card,
    ];
    if (theme.isAlphabetical) {
      cards.sort((a, b) => FoldedText.compare(_sortKey(a), _sortKey(b)));
    }
    return GroupFile(
      name: edition.groupName,
      cards: cards,
      images: {for (final file in files) ...file.images},
    );
  }

  GroupFile _read(ReadyGroupTheme theme, Uint8List bytes) =>
      switch (theme.format) {
        ReadyGroupFormat.text => _readText(utf8.decode(bytes)),
        ReadyGroupFormat.groupFile => _archive.decode(bytes),
      };

  GroupFile _readText(String text) => GroupFile(
    name: '',
    cards: [
      for (final draft in BulkCardParser.parse(
        text,
        BulkCardParser.defaultSeparator,
      ).drafts)
        GroupFileCard(frontText: draft.front, backText: draft.back),
    ],
  );

  /// The front of a card, or its back when the front is an image alone.
  String _sortKey(GroupFileCard card) => card.frontText ?? card.backText ?? '';

  /// Creates the group [name] with the cards of [edition], pending in their
  /// order; it follows the global review schedule, without the back nor a
  /// distillation. A group already named [name] is returned as it is instead
  /// of being created again, so that asking twice makes no duplicate.
  /// Returns the id of the group.
  Future<int> createOrFind(
    ReadyGroupEdition edition, {
    required String name,
  }) async {
    final existingId = await _groups.findIdByName(name);
    if (existingId != null) {
      return existingId;
    }
    final source = GroupFileSource(await load(edition));
    final report = await _imports.import(source, [
      (group: source.groups.single, name: name),
    ]);
    return report.groupIds.single;
  }
}
