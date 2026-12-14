import 'localized_text.dart';
import 'ready_group_part.dart';

/// A way to split the cards of ready-group themes into parts, shared by the
/// themes split so: the continents for the capitals. Its whole
/// gathers all the parts, so that each card is written once.
class ReadyGroupSplit {
  const ReadyGroupSplit({
    required this.id,
    required this.label,
    required this.summary,
    required this.whole,
    required this.parts,
  });

  final String id;

  /// The title of the choice of a part ("Continent").
  final LocalizedText label;

  /// The line under a theme split so ("World or by continent").
  final LocalizedText summary;

  /// The variant that has no file of its own: every part together.
  final ReadyGroupPart whole;

  /// The variants written in a file each.
  final List<ReadyGroupPart> parts;
}
