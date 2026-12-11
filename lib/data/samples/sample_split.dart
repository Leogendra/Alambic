import 'localized_text.dart';
import 'sample_part.dart';

/// A way to split the cards of sample themes into parts, shared by the
/// themes split so: the regions of the world for the capitals. Its whole
/// gathers all the parts, so that each card is written once.
class SampleSplit {
  const SampleSplit({
    required this.id,
    required this.label,
    required this.summary,
    required this.whole,
    required this.parts,
  });

  final String id;

  /// The title of the choice of a part ("Region").
  final LocalizedText label;

  /// The line under a theme split so ("World or by region").
  final LocalizedText summary;

  /// The variant that has no file of its own: every part together.
  final SamplePart whole;

  /// The variants written in a file each.
  final List<SamplePart> parts;
}
