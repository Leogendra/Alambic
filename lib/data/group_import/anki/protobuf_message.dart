import 'dart:convert';
import 'dart:typed_data';

/// The fields of a protobuf message, by number. The app reads five fields of
/// the Anki messages in all, which does not call for their generated classes.
class ProtobufMessage {
  /// Throws a [FormatException] for bytes that are not a protobuf message.
  factory ProtobufMessage.decode(Uint8List bytes) {
    final integers = <int, int>{};
    final blocks = <int, List<Uint8List>>{};
    var position = 0;

    int readVarint() {
      var value = 0;
      for (var shift = 0; shift < 64; shift += 7) {
        if (position >= bytes.length) {
          throw const FormatException('protobuf message cut short');
        }
        final byte = bytes[position++];
        value |= (byte & 0x7f) << shift;
        if (byte < 0x80) {
          return value;
        }
      }
      throw const FormatException('protobuf integer too long');
    }

    Uint8List readBlock(int length) {
      if (length < 0 || length > bytes.length - position) {
        throw const FormatException('protobuf message cut short');
      }
      final block = Uint8List.sublistView(bytes, position, position + length);
      position += length;
      return block;
    }

    while (position < bytes.length) {
      final key = readVarint();
      final field = key >> 3;
      switch (key & 7) {
        case 0:
          integers[field] = readVarint();
        case 1:
          readBlock(8);
        case 2:
          (blocks[field] ??= []).add(readBlock(readVarint()));
        case 5:
          readBlock(4);
        case final type:
          throw FormatException('unknown protobuf type $type');
      }
    }
    return ProtobufMessage._(integers, blocks);
  }

  const ProtobufMessage._(this._integers, this._blocks);

  final Map<int, int> _integers;
  final Map<int, List<Uint8List>> _blocks;

  /// 0 when the message leaves the field out, as protobuf does.
  int integer(int field) => _integers[field] ?? 0;

  /// Empty when the message leaves the field out.
  String text(int field) => switch (_blocks[field]) {
    null => '',
    final blocks => utf8.decode(blocks.last),
  };

  /// The messages of a repeated field.
  List<ProtobufMessage> messages(int field) => [
    for (final block in _blocks[field] ?? const <Uint8List>[])
      ProtobufMessage.decode(block),
  ];
}
