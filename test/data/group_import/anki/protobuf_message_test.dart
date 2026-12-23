import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/group_import/anki/protobuf_message.dart';

void main() {
  ProtobufMessage decode(List<int> bytes) =>
      ProtobufMessage.decode(Uint8List.fromList(bytes));

  test('reads the integers, the texts and the repeated messages', () {
    final message = decode([
      0x08, 0xac, 0x02, // field 1: 300
      0x12, 0x02, 0xc3, 0xa9, // field 2: "é"
      0x1a, 0x02, 0x08, 0x01, // field 3: { field 1: 1 }
      0x1a, 0x02, 0x08, 0x02, // field 3: { field 1: 2 }
    ]);

    expect(message.integer(1), 300);
    expect(message.text(2), 'é');
    expect(message.messages(3).map((entry) => entry.integer(1)), [1, 2]);
  });

  test('gives the default value of a field left out', () {
    final message = decode([]);

    expect(message.integer(1), 0);
    expect(message.text(2), '');
    expect(message.messages(3), isEmpty);
  });

  test('skips the numbers of a fixed size', () {
    final message = decode([
      0x0d, 1, 2, 3, 4, // field 1: 32 bits
      0x11, 1, 2, 3, 4, 5, 6, 7, 8, // field 2: 64 bits
      0x18, 0x05, // field 3: 5
    ]);

    expect(message.integer(3), 5);
  });

  test('refuses bytes that are no message', () {
    for (final bytes in [
      [0x08], // no value
      [0x12, 0x05, 0x61], // cut short
      [0x0b], // unknown type
      List.filled(12, 0xff), // endless integer
    ]) {
      expect(() => decode(bytes), throwsFormatException, reason: '$bytes');
    }
  });
}
