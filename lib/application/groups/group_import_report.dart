/// What an import created.
class GroupImportReport {
  const GroupImportReport({required this.groupIds, required this.skippedCards});

  /// In the order the groups were asked for.
  final List<int> groupIds;

  /// The cards of these groups that could not be taken from the file.
  final int skippedCards;
}
