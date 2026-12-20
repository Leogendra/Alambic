import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/data/about/app_links.dart';

void main() {
  test('the contact mail ends on the version, with no "+" for its spaces', () {
    final mail = AppLinks.contactEmail('1.4.0');
    expect(
      mail.toString(),
      'mailto:contact@alambic.gatienh.fr'
      '?subject=Alambic&body=%0A%0A--%0AAlambic%201.4.0',
    );
    expect(mail.path, AppLinks.contactAddress);
    expect(mail.queryParameters['body'], '\n\n--\nAlambic 1.4.0');
  });
}
