import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/text/folded_text.dart';

void main() {
  test('folds case and accents', () {
    expect(FoldedText.fold('Égypte'), 'egypte');
    expect(FoldedText.fold('Îles Cook'), 'iles cook');
    expect(FoldedText.fold('Œuvre'), 'oeuvre');
    expect(FoldedText.fold('São Tomé'), 'sao tome');
  });

  test('sorts alphabetically whatever the case and the accents', () {
    final countries = [
      'Espagne',
      'Égypte',
      'Danemark',
      'Îles Cook',
      'Bénin',
      'Burundi',
      'DR Congo',
      'Dominica',
    ]..sort(FoldedText.compare);
    expect(countries, [
      'Bénin',
      'Burundi',
      'Danemark',
      'Dominica',
      'DR Congo',
      'Égypte',
      'Espagne',
      'Îles Cook',
    ]);
  });

  test('texts that fold alike keep a fixed order', () {
    expect(FoldedText.compare('Congo', 'congo'), lessThan(0));
    expect(FoldedText.compare('congo', 'Congo'), greaterThan(0));
    expect(FoldedText.compare('Congo', 'Congo'), 0);
  });
}
