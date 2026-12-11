import '../../data/samples/sample_edition.dart';
import '../../data/samples/sample_part.dart';
import '../../data/samples/sample_theme.dart';
import '../../domain/cards/bulk/bulk_card_draft.dart';
import '../../domain/cards/bulk/bulk_card_parser.dart';
import '../../domain/text/folded_text.dart';
import '../cards/card_draft.dart';
import '../cards/card_service.dart';
import 'group_service.dart';

/// Creates the groups of example cards shipped with the app, on "Get started"
/// at the end of the onboarding or from "New" in the Groups tab. Such a group
/// is an ordinary group afterwards.
class SampleGroupService {
  const SampleGroupService({
    required this._groups,
    required this._cards,
    required this._loadPart,
  });

  final GroupService _groups;
  final CardService _cards;

  /// The text of the cards of a part of a theme in a language, one
  /// `front;back` line per card.
  final Future<String> Function(
    SampleTheme theme,
    SamplePart part,
    String languageCode,
  )
  _loadPart;

  /// The cards of [edition], in their queue order: the cards of each of its
  /// parts, a card written in two parts kept once, sorted by their front when
  /// its theme is alphabetical.
  Future<List<BulkCardDraft>> cards(SampleEdition edition) async {
    final theme = edition.theme;
    final texts = await Future.wait([
      for (final part in theme.partsOf(edition.variant))
        _loadPart(theme, part, edition.languageCode),
    ]);
    final seen = <(String, String)>{};
    final drafts = [
      for (final text in texts)
        for (final draft in BulkCardParser.parse(
          text,
          BulkCardParser.defaultSeparator,
        ).drafts)
          if (seen.add((draft.front, draft.back))) draft,
    ];
    if (theme.isAlphabetical) {
      drafts.sort((a, b) => FoldedText.compare(a.front, b.front));
    }
    return drafts;
  }

  /// Creates the group [name] with the cards of [edition], pending in their
  /// order; it follows the global preset, without the back nor a
  /// distillation. A group already named [name] is returned as it is instead
  /// of being created again, so that asking twice makes no duplicate.
  /// Returns the id of the group.
  Future<int> createOrFind(
    SampleEdition edition, {
    required String name,
  }) async {
    final existingId = await _groups.findIdByName(name);
    if (existingId != null) {
      return existingId;
    }
    final drafts = await cards(edition);
    final groupId = await _groups.create(name);
    await _cards.createAll([
      for (final draft in drafts)
        CardDraft(
          frontText: draft.front,
          backText: draft.back,
          groupId: groupId,
        ),
    ]);
    return groupId;
  }
}
