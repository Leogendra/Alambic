/// Why a file cannot be imported.
enum InvalidGroupFileKind {
  /// Neither a group of Alambic, a package of Anki nor a CSV file.
  notAGroupFile,

  /// Written by a version of Alambic or Anki whose format this app cannot
  /// read.
  incompatibleVersion,

  /// A known format whose content is damaged or incomplete.
  corrupted,

  /// A file that would take too much memory or space to read.
  tooLarge,

  /// A package of Anki without any card that Alambic can show.
  noCard,
}
