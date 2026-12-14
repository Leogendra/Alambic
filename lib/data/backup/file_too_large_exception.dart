/// A picked file over the size the caller agreed to read. Thrown before the
/// file is held in memory.
class FileTooLargeException implements Exception {
  const FileTooLargeException(this.maxBytes);

  final int maxBytes;

  @override
  String toString() => 'FileTooLargeException: over $maxBytes bytes';
}
