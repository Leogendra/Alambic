import 'invalid_group_file_kind.dart';

/// A file refused as a group. Thrown before anything is created.
class InvalidGroupFileException implements Exception {
  const InvalidGroupFileException(this.kind, this.detail);

  final InvalidGroupFileKind kind;
  final String detail;

  @override
  String toString() => 'InvalidGroupFileException(${kind.name}): $detail';
}
