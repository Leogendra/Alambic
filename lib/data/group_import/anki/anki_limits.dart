/// How large the parts of an Anki package may be once inflated, which keeps a
/// zip bomb out.
class AnkiLimits {
  const AnkiLimits({
    this.collectionBytes = 300 * 1024 * 1024,
    this.mediaListBytes = 50 * 1024 * 1024,
    this.imageBytes = 25 * 1024 * 1024,
  });

  /// The SQLite collection: 300 MB, some 100,000 notes. It is inflated on the
  /// disk, not in memory.
  final int collectionBytes;

  /// The list of the media files: 50 MB, some 500,000 files.
  final int mediaListBytes;

  /// An image: 25 MB. They are read one at a time.
  final int imageBytes;
}
