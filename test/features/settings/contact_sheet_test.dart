import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/application/about/about_providers.dart';
import 'package:alambic/data/about/app_links.dart';
import 'package:alambic/features/settings/contact_sheet.dart';
import 'package:alambic/l10n/generated/app_localizations.dart';

import '../../support/fake_app_about.dart';
import '../../support/screen_harness.dart';

/// A screen with a button that opens the sheet.
class _Opener extends StatelessWidget {
  const _Opener();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () => showContactSheet(context),
        child: const Text('Open'),
      ),
    ),
  );
}

void main() {
  late FakeAppAbout about;

  setUp(() => about = FakeAppAbout());

  Future<void> openSheet(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
  }) async {
    await pumpScreen(
      tester,
      const _Opener(),
      brightness: brightness,
      locale: locale,
      overrides: [appAboutProvider.overrideWithValue(about)],
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  for (final (locale, brightness, shot) in [
    (const Locale('en'), Brightness.light, 'contact'),
    (const Locale('en'), Brightness.dark, 'contact_dark'),
    (const Locale('fr'), Brightness.light, 'contact_french'),
  ]) {
    testWidgets('the sheet, in $locale and ${brightness.name} theme', (
      tester,
    ) async {
      await openSheet(tester, brightness: brightness, locale: locale);
      final strings = lookupAppLocalizations(locale);
      for (final text in [
        strings.settingsContact,
        strings.contactIntro,
        strings.contactEmail,
        strings.contactGithub,
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      await captureShot(tester, find.byType(BottomSheet), shot);
      await expectNoOverflow(tester);
    });
  }

  testWidgets('"Send an email" opens a mail with the version, and closes', (
    tester,
  ) async {
    await openSheet(tester);
    await tester.tap(find.text(l10n.contactEmail));
    await tester.pumpAndSettle();
    expect(about.opened, [AppLinks.contactEmail('1.0.0')]);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('the GitHub button opens the issue forms, and closes', (
    tester,
  ) async {
    await openSheet(tester);
    await tester.tap(find.text(l10n.contactGithub));
    await tester.pumpAndSettle();
    expect(about.opened, [AppLinks.newIssue]);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('without a mail app, the address is copied and a snackbar '
      'says so', (tester) async {
    final copied = <String>[];
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    about.opens = false;
    await openSheet(tester);
    await tester.tap(find.text(l10n.contactEmail));
    await tester.pumpAndSettle();
    expect(copied, [AppLinks.contactAddress]);
    expect(
      find.text(l10n.contactNoEmailApp(AppLinks.contactAddress)),
      findsOneWidget,
    );
    await captureShot(tester, find.byType(Scaffold), 'contact_no_email_app');
  });
}
