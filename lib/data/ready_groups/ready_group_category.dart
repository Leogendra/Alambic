import 'localized_text.dart';

/// A heading of the ready-group themes, such as geography.
class ReadyGroupCategory {
  const ReadyGroupCategory({required this.id, required this.names});

  final String id;
  final LocalizedText names;
}
