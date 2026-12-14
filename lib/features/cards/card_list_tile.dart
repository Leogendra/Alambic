import 'package:material_ui/material_ui.dart';

import '../../app/theme/alambic_colors.dart';
import '../../domain/cards/card_side.dart';
import '../../domain/cards/flashcard.dart';
import 'card_image.dart';
import 'card_status_formatter.dart';

/// A card in a list: the face it leads with ([side]), the other face under it
/// unless [showBack] is off, and where it stands ("4 d", "learned"), in
/// accent when it is a date. The image of the leading face shows as a
/// thumbnail; a face without text leaves its line out.
class CardListTile extends StatelessWidget {
  const CardListTile({
    required this.card,
    required this.formatter,
    required this.onTap,
    this.side = CardSide.front,
    this.mark,
    this.showStanding = true,
    this.showBack = true,
    super.key,
  });

  final Flashcard card;
  final CardStatusFormatter formatter;
  final VoidCallback onTap;

  /// The face on the first line, the other one being the second.
  final CardSide side;

  /// Whether to show the face that is not [side] under it.
  final bool showBack;

  /// Whether to say where the card stands; a [mark] is shown regardless.
  final bool showStanding;

  /// Shown instead of where the card stands, such as "next" for the head of
  /// the queue.
  final String? mark;

  @override
  Widget build(BuildContext context) {
    final colors = AlambicColors.of(context);
    final highlighted = mark == null && formatter.hasDate(card);
    final leading = card.face(side);
    final leadingText = leading.text;
    final second = showBack ? card.face(side.opposite).text : null;
    final leadingImage = leading.imagePath;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            if (leadingImage != null) ...[
              CardImage.stored(
                leadingImage,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                radius: 8,
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  if (leadingText != null)
                    Text(
                      leadingText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (second != null)
                    Text(
                      second,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (mark != null || showStanding) ...[
              const SizedBox(width: 12),
              Text(
                mark ?? formatter.standing(card),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: highlighted ? colors.accentText : colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
