/// Why a file cannot be imported as a group.
enum InvalidGroupFileKind {
  /// Not a zip file, or a zip file that Alambic did not write.
  notAGroupFile,

  /// Written by a version of the app whose format this one cannot read.
  incompatibleVersion,

  /// A group file of Alambic whose content is damaged or incomplete.
  corrupted,

  /// A group file that would take too much memory to read.
  tooLarge,
}
