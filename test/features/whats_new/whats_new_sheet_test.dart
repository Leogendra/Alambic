import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/domain/whats_new/release_notes.dart';
import 'package:alambic/features/whats_new/whats_new_sheet.dart';
import 'package:alambic/l10n/generated/app_localizations.dart';

import '../../support/screen_harness.dart';

const _notes = ReleaseNotes(
  version: '1.3.0',
  pointsByLanguage: {
    'en': ['Share a group as a file.', 'Mix the groups.'],
    'fr': ['Partagez un groupe sous forme de fichier.'],
  },
);

/// A screen with a button that opens the sheet.
class _Opener extends StatelessWidget {
  const _Opener(this.notes);

  final ReleaseNotes notes;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () => showWhatsNewSheet(context, notes),
        child: const Text('Open'),
      ),
    ),
  );
}

void main() {
  Future<void> openSheet(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
    ReleaseNotes notes = _notes,
  }) async {
    await pumpScreen(
      tester,
      _Opener(notes),
      brightness: brightness,
      locale: locale,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  for (final brightness in Brightness.values) {
    testWidgets('the sheet lists the points under the version in '
        '${brightness.name} theme', (tester) async {
      await openSheet(tester, brightness: brightness);
      expect(find.text(l10n.whatsNewTitle('1.3.0')), findsOneWidget);
      expect(find.text('Share a group as a file.'), findsOneWidget);
      expect(find.text('Mix the groups.'), findsOneWidget);
      await captureShot(
        tester,
        find.byType(BottomSheet),
        'whats_new_${brightness.name}',
      );
      await expectNoOverflow(tester);
    });
  }

  testWidgets('the sheet speaks French', (tester) async {
    await openSheet(tester, locale: const Locale('fr'));
    final french = lookupAppLocalizations(const Locale('fr'));
    expect(find.text(french.whatsNewTitle('1.3.0')), findsOneWidget);
    expect(
      find.text('Partagez un groupe sous forme de fichier.'),
      findsOneWidget,
    );
    await captureShot(tester, find.byType(BottomSheet), 'whats_new_fr');
  });

  testWidgets('long notes scroll within 60% of the screen', (tester) async {
    final longNotes = ReleaseNotes(
      version: '1.3.0',
      pointsByLanguage: {
        'en': [for (var index = 0; index < 30; index++) 'Point $index'],
      },
    );
    await openSheet(tester, notes: longNotes);
    final height = tester.getSize(find.byType(BottomSheet)).height;
    expect(height, lessThanOrEqualTo(phoneSize.height * 0.6));
    expect(find.text('Point 29'), findsNothing);
  });

  testWidgets('"Got it" closes the sheet', (tester) async {
    await openSheet(tester);
    await tester.tap(find.text(l10n.whatsNewDismiss));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });
}
