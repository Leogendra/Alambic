import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/sample_group_labels.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/choice_tile.dart';
import '../../app/widgets/surface_panel.dart';
import '../../application/groups/sample_group_providers.dart';
import '../../data/group_file/group_file.dart';
import '../../data/samples/sample_edition.dart';
import '../../data/samples/sample_part.dart';
import '../../data/samples/sample_theme.dart';
import '../../l10n/generated/app_localizations.dart';

/// Bottom sheet to pick a sample group of [theme] with its cards in
/// [languageCode]: its variant when it is split, under the title of the
/// split, the whole by default, above the name, the number of cards and the
/// first cards of the group. A theme that is not split is titled with its
/// name. Returns the edition to create, or `null` when dismissed.
Future<SampleEdition?> showSampleGroupSheet(
  BuildContext context,
  SampleTheme theme, {
  required String languageCode,
}) => showModalBottomSheet<SampleEdition>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => _SampleGroupSheet(theme, languageCode),
);

class _SampleGroupSheet extends ConsumerStatefulWidget {
  const _SampleGroupSheet(this.theme, this.languageCode);

  final SampleTheme theme;
  final String languageCode;

  @override
  ConsumerState<_SampleGroupSheet> createState() => _SampleGroupSheetState();
}

class _SampleGroupSheetState extends ConsumerState<_SampleGroupSheet> {
  late SamplePart _variant = widget.theme.whole;

  /// The cards last read, shown while those of a new choice are read, so
  /// that the sheet keeps its height. `null` until the first are read.
  List<GroupFileCard>? _shownCards;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final SampleEdition edition = (
      theme: widget.theme,
      variant: _variant,
      languageCode: widget.languageCode,
    );
    final cards = _shownCards =
        ref.watch(sampleGroupProvider(edition)).value?.cards ?? _shownCards;
    final split = widget.theme.split;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Text(
              sampleLabel(
                context,
                split?.label ?? widget.theme.names,
                widget.languageCode,
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (split != null) ...[_variantGrid(), const SizedBox(height: 20)],
          _Preview(name: edition.groupName, cards: cards),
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
  Widget _variantGrid() {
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
                    label: sampleLabel(
                      context,
                      variant.names,
                      widget.languageCode,
                    ),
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
  final List<GroupFileCard>? cards;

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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
                        ..._face(
                          card.frontText,
                          card.frontImage,
                          colors,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: '  →  ',
                          style: TextStyle(color: colors.textSecondary),
                        ),
                        ..._face(card.backText, card.backImage, colors),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  /// The text of a face, preceded by an icon when it holds an image.
  static List<InlineSpan> _face(
    String? text,
    String? image,
    AlambicColors colors, {
    TextStyle? style,
  }) => [
    if (image != null)
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Icon(
          Icons.image_outlined,
          size: 18,
          color: colors.textSecondary,
        ),
      ),
    if (image != null && text != null) const TextSpan(text: ' '),
    if (text != null) TextSpan(text: text, style: style),
  ];
}
