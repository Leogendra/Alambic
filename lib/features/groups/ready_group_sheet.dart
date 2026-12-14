import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formatting/ready_group_labels.dart';
import '../../app/theme/alambic_colors.dart';
import '../../app/widgets/choice_tile.dart';
import '../../app/widgets/surface_panel.dart';
import '../../application/groups/ready_group_providers.dart';
import '../../data/group_file/group_file.dart';
import '../../data/ready_groups/ready_group_edition.dart';
import '../../data/ready_groups/ready_group_part.dart';
import '../../data/ready_groups/ready_group_theme.dart';
import '../../l10n/generated/app_localizations.dart';

/// Bottom sheet to pick a ready-to-use group of [theme] with its cards in
/// [languageCode]: its variant when it is split, under the title of the
/// split, the whole by default, above the name, the number of cards and the
/// first cards of the group. A theme that is not split is titled with its
/// name. Returns the edition to create, or `null` when dismissed.
Future<ReadyGroupEdition?> showReadyGroupSheet(
  BuildContext context,
  ReadyGroupTheme theme, {
  required String languageCode,
}) => showModalBottomSheet<ReadyGroupEdition>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => _ReadyGroupSheet(theme, languageCode),
);

class _ReadyGroupSheet extends ConsumerStatefulWidget {
  const _ReadyGroupSheet(this.theme, this.languageCode);

  final ReadyGroupTheme theme;
  final String languageCode;

  @override
  ConsumerState<_ReadyGroupSheet> createState() => _ReadyGroupSheetState();
}

class _ReadyGroupSheetState extends ConsumerState<_ReadyGroupSheet> {
  late ReadyGroupPart _variant = widget.theme.whole;

  /// The group last read, shown while the one of a new choice is read, so
  /// that the sheet keeps its height. `null` until the first is read.
  GroupFile? _shownGroup;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ReadyGroupEdition edition = (
      theme: widget.theme,
      variant: _variant,
      languageCode: widget.languageCode,
    );
    final group = _shownGroup =
        ref.watch(readyGroupProvider(edition)).value ?? _shownGroup;
    final split = widget.theme.split;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Text(
              readyGroupLabel(
                context,
                split?.label ?? widget.theme.names,
                widget.languageCode,
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (split != null) ...[_variantGrid(), const SizedBox(height: 20)],
          _Preview(name: edition.groupName, group: group),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(edition),
            child: Text(strings.readyGroupSheetCreate),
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
                    label: readyGroupLabel(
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
  const _Preview({required this.name, required this.group});

  final String name;

  /// `null` while the first cards of the sheet are read.
  final GroupFile? group;

  static const int _shownCardCount = 3;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = AlambicColors.of(context);
    final group = this.group;
    final cards = group?.cards;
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
                  strings.readyGroupSheetFirstCards.toUpperCase(),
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
                          group!.images,
                          colors,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: '  →  ',
                          style: TextStyle(color: colors.textSecondary),
                        ),
                        ..._face(
                          card.backText,
                          card.backImage,
                          group.images,
                          colors,
                        ),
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

  /// The text of a face, preceded by a thumbnail when it holds an image.
  static List<InlineSpan> _face(
    String? text,
    String? image,
    Map<String, Uint8List> images,
    AlambicColors colors, {
    TextStyle? style,
  }) => [
    if (image != null)
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: _Thumbnail(bytes: images[image], colors: colors),
      ),
    if (image != null && text != null) const TextSpan(text: ' '),
    if (text != null) TextSpan(text: text, style: style),
  ];
}

/// An image of a card at the height of a line of text, or an icon when the
/// image is missing or cannot be decoded.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.bytes, required this.colors});

  final Uint8List? bytes;
  final AlambicColors colors;

  static const double _height = 20;

  /// Wide enough for the widest image, so that the arrows of the lines align.
  static const double _width = 30;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      Icons.image_outlined,
      size: 18,
      color: colors.textSecondary,
    );
    final bytes = this.bytes;
    if (bytes == null) return icon;
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Image.memory(
        bytes,
        width: _width,
        height: _height,
        cacheHeight: (_height * 2).round(),
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => icon,
      ),
    );
  }
}
