import '../cards/card_side.dart';

/// Which face each display of a card of a group asks.
enum AskedSides {
  /// Always the front.
  front,

  /// Always the back, answered with the front.
  back,

  /// The front or the back, one chance in two, drawn at every display.
  random;

  /// The face the lists and the card sheet lead with: the back when it is
  /// always asked, the front otherwise, since a random draw has no single
  /// face to lead with.
  CardSide get shownSide => switch (this) {
    AskedSides.back => CardSide.back,
    AskedSides.front || AskedSides.random => CardSide.front,
  };
}
