import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/group_import/csv/csv_text.dart';

void main() {
  test('reads UTF-8, with or without a byte order mark', () {
    final bytes = utf8.encode('cœur;été');

    expect(CsvText.decode(bytes), 'cœur;été');
    expect(
      CsvText.decode(Uint8List.fromList([0xEF, 0xBB, 0xBF, ...bytes])),
      'cœur;été',
    );
  });

  test('reads what Excel saves in Windows-1252', () {
    final bytes = Uint8List.fromList([
      ...ascii.encode('c'),
      0x9C,
      ...ascii.encode('ur;'),
      0xE9,
      ...ascii.encode('t'),
      0xE9,
      ...ascii.encode(' 5'),
      0x80,
      ...ascii.encode(' l'),
      0x92,
      0x9F,
    ]);

    expect(CsvText.decode(bytes), 'cœur;été 5€ l’Ÿ');
  });

  test('tells a text from another file', () {
    expect(CsvText.isText(utf8.encode('é\t"a"\r\nb')), isTrue);
    expect(CsvText.isText(Uint8List.fromList([0x50, 0x4B, 3, 4])), isFalse);
    expect(CsvText.isText(Uint8List(0)), isFalse);
  });
}
