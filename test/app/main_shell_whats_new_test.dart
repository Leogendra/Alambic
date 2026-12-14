import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/app/shell/main_shell.dart';
import 'package:alambic/application/notifications/notification_providers.dart';
import 'package:alambic/application/preferences/interface_settings_providers.dart';
import 'package:alambic/application/whats_new/whats_new_providers.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/preferences/interface_settings.dart';
import 'package:alambic/data/whats_new/release_notes_catalog.dart';

import '../support/fake_interface_settings_store.dart';
import '../support/fake_notifications.dart';
import '../support/sample_data.dart';
import '../support/screen_harness.dart';
import '../support/test_database.dart';

/// `FakeAppAbout` reports version 1.0.0.
const _installedVersion = '1.0.0';

void main() {
  late AlambicDatabase database;
  late FakeInterfaceSettingsStore store;

  setUp(() {
    database = openTestDatabase();
    store = FakeInterfaceSettingsStore();
  });

  tearDown(() => closeTestDatabase(database));

  Future<void> pumpShell(
    WidgetTester tester, {
    String notesVersion = _installedVersion,
    bool launchedByNotification = false,
    Duration? launchDetailsDelay,
  }) => pumpScreen(
    tester,
    const MainShell(),
    overrides: [
      ...screenOverrides(database, sampleNow),
      alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
      interfaceSettingsStoreProvider.overrideWithValue(store),
      initialInterfaceSettingsProvider.overrideWithValue(store.saved),
      releaseNotesCatalogProvider.overrideWithValue(
        ReleaseNotesCatalog.parse(
          '{"$notesVersion": {"en": ["Something new."]}}',
        ),
      ),
      launchedByNotificationProvider.overrideWithValue(
        launchDetailsDelay == null
            ? Future.value(launchedByNotification)
            : Future.delayed(launchDetailsDelay, () => launchedByNotification),
      ),
    ],
  );

  testWidgets('an update opens the sheet, and closing it records the version', (
    tester,
  ) async {
    store.saved = const InterfaceSettings(
      onboardingDone: true,
      lastSeenVersion: '0.9.0',
    );
    await pumpShell(tester);
    expect(find.text(l10n.whatsNewTitle(_installedVersion)), findsOneWidget);
    expect(find.text('Something new.'), findsOneWidget);
    await tester.tap(find.text(l10n.whatsNewDismiss));
    await tester.pumpAndSettle();
    expect(store.saved.lastSeenVersion, _installedVersion);
  });

  // On a phone, the launch details come from the platform after the first
  // frames: the pending notes must survive the wait.
  testWidgets('an update opens the sheet when the launch details come late', (
    tester,
  ) async {
    store.saved = const InterfaceSettings(
      onboardingDone: true,
      lastSeenVersion: '0.9.0',
    );
    await pumpShell(
      tester,
      launchDetailsDelay: const Duration(milliseconds: 500),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Something new.'), findsOneWidget);
  });

  testWidgets('the version already seen opens no sheet', (tester) async {
    store.saved = const InterfaceSettings(
      onboardingDone: true,
      lastSeenVersion: _installedVersion,
    );
    await pumpShell(tester);
    expect(find.text('Something new.'), findsNothing);
  });

  testWidgets('a version without notes opens no sheet', (tester) async {
    store.saved = const InterfaceSettings(
      onboardingDone: true,
      lastSeenVersion: '0.9.0',
    );
    await pumpShell(tester, notesVersion: '2.0.0');
    expect(find.text('Something new.'), findsNothing);
  });

  testWidgets('a launch from a notification waits for the next launch', (
    tester,
  ) async {
    store.saved = const InterfaceSettings(
      onboardingDone: true,
      lastSeenVersion: '0.9.0',
    );
    await pumpShell(tester, launchedByNotification: true);
    expect(find.text('Something new.'), findsNothing);
    expect(store.saved.lastSeenVersion, '0.9.0');
  });

  testWidgets('the About section reopens the notes of the installed version', (
    tester,
  ) async {
    store.saved = const InterfaceSettings(
      onboardingDone: true,
      lastSeenVersion: _installedVersion,
    );
    await pumpShell(tester);
    await tester.tap(find.text(l10n.tabSettings));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.settingsWhatsNew));
    await tester.pumpAndSettle();
    expect(find.text('Something new.'), findsOneWidget);
  });
}
