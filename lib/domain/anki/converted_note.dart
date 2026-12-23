import 'card_face_content.dart';

/// A card of another app once converted.
typedef ConvertedCard = ({CardFaceContent front, CardFaceContent back});

/// The cards kept from an Anki note, and how many could not be.
class ConvertedNote {
  const ConvertedNote({required this.cards, required this.skippedCards});

  final List<ConvertedCard> cards;
  final int skippedCards;
}
