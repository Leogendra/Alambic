import '../group_file/group_file.dart';

/// A group read from a file and not created yet: its name, its cards in
/// order, and how many cards of the file it could not take.
class ImportedGroup {
  const ImportedGroup({
    required this.name,
    required this.cards,
    this.skippedCards = 0,
  });

  final String name;
  final List<GroupFileCard> cards;
  final int skippedCards;
}
