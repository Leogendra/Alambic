import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/sample_group_labels.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/choice_tile.dart';
import '../../app/widgets/section_label.dart';
import '../../app/widgets/segment_option.dart';
import '../../app/widgets/segmented_choice.dart';
import '../../app/widgets/surface_panel.dart';
import '../../application/groups/sample_group_providers.dart';
import '../../data/samples/sample_edition.dart';
import '../../data/samples/sample_theme.dart';
import '../../data/samples/sample_variant.dart';
import '../../domain/cards/bulk/bulk_card_draft.dart';
import '../../l10n/generated/app_localizations.dart';

/// Bottom sheet to pick a sample group of [theme]: its variant, the whole
/// by default, and the language of its cards, the app's by default, above
/// the name, the number of cards and the first cards of the group. Returns
/// the edition to create, or `null` when dismissed.
Future<SampleEdition?> showSampleGroupSheet(
  BuildContext context,
  SampleTheme theme,
) => showModalBottomSheet<SampleEdition>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => _SampleGroupSheet(theme),
);

class _SampleGroupSheet extends ConsumerStatefulWidget {
  const _SampleGroupSheet(this.theme);

  final SampleTheme theme;

  @override
  ConsumerState<_SampleGroupSheet> createState() => _SampleGroupSheetState();
}

class _SampleGroupSheetState extends ConsumerState<_SampleGroupSheet> {
  late SampleVariant _variant = widget.theme.whole;

  /// `null` until the user picks one.
  String? _languageCode;

  /// The cards last read, shown while those of a new choice are read, so
  /// that the sheet keeps its height. `null` until the first are read.
  List<BulkCardDraft>? _shownCards;

  /// The language of the app when the theme is written in it, its first
  /// language otherwise.
  String get _defaultLanguageCode {
    final appLanguageCode = Localizations.localeOf(context).languageCode;
    final languageCodes = widget.theme.languageCodes;
    return languageCodes.contains(appLanguageCode)
        ? appLanguageCode
        : languageCodes.first;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final SampleEdition edition = (
      theme: widget.theme,
      variant: _variant,
      languageCode: _languageCode ?? _defaultLanguageCode,
    );
    final cards = _shownCards =
        ref.watch(sampleCardsProvider(edition)).value ?? _shownCards;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Text(
              strings.sampleThemeName(widget.theme),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          SectionLabel(strings.sampleSheetVariant),
          _variantGrid(strings),
          const SizedBox(height: 20),
          SectionLabel(strings.sampleSheetLanguage),
          SegmentedChoice<String>(
            options: [
              for (final languageCode in widget.theme.languageCodes)
                SegmentOption(
                  languageCode,
                  languageStrings(languageCode).languageName,
                ),
            ],
            selected: edition.languageCode,
            onSelected: (languageCode) =>
                setState(() => _languageCode = languageCode),
          ),
          const SizedBox(height: 20),
          _Preview(name: editionGroupName(edition), cards: cards),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(edition),
            child: Text(strings.sampleSheetCreate),
          ),
        ],
      ),
    );
  }

  /// The variants two by two, the whole first.
  Widget _variantGrid(AppLocalizations strings) {
    final variants = widget.theme.variants;
    return Column(
      spacing: 8,
      children: [
        for (var index = 0; index < variants.length; index += 2)
          Row(
            spacing: 8,
            children: [
              for (final variant in variants.skip(index).take(2))
                Expanded(
                  child: ChoiceTile(
                    label: strings.sampleVariantName(variant),
                    isSelected: variant == _variant,
                    onTap: () => setState(() => _variant = variant),
                  ),
                ),
              if (index + 1 == variants.length)
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
      ],
    );
  }
}

/// The group to create: its name and its number of cards, then its first
/// cards.
class _Preview extends StatelessWidget {
  const _Preview({required this.name, required this.cards});

  final String name;

  /// `null` while the first cards of the sheet are read.
  final List<BulkCardDraft>? cards;

  static const int _shownCardCount = 3;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = AlambicColors.of(context);
    final cards = this.cards;
    return SurfacePanel(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              // Empty while the first cards are read, so that this line keeps
              // its height.
              Text(
                cards == null ? '' : strings.cardCount(cards.length),
                style: TextStyle(fontSize: 14, color: colors.textSecondary),
              ),
            ],
          ),
        ),
        if (cards != null && cards.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(
                  strings.sampleSheetFirstCards.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                    color: colors.textSecondary,
                  ),
                ),
                for (final card in cards.take(_shownCardCount))
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: card.front,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: '  →  ',
                          style: TextStyle(color: colors.textSecondary),
                        ),
                        TextSpan(text: card.back),
                      ],
                    ),
                    style: const TextStyle(fontSize: 15),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
