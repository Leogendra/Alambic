import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/app/alambic_app.dart';
import 'package:alambic/app/shell/main_shell.dart';
import 'package:alambic/application/notifications/notification_providers.dart';
import 'package:alambic/application/preferences/interface_settings_providers.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/preferences/interface_settings.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/notification_settings_repository.dart';
import 'package:alambic/domain/notifications/notification_guards.dart';
import 'package:alambic/domain/notifications/reminder_settings.dart';
import 'package:alambic/domain/scheduling/clock_time.dart';
import 'package:alambic/features/groups/group_detail_screen.dart';
import 'package:alambic/features/onboarding/onboarding_screen.dart';

import '../../support/fake_interface_settings_store.dart';
import '../../support/fake_notifications.dart';
import '../../support/fixed_clock.dart';
import '../../support/screen_harness.dart';
import '../../support/sample_data.dart';
import '../../support/test_database.dart';
import '../../support/test_screen.dart';

void main() {
  late AlambicDatabase database;
  late FakeAlarmScheduler alarms;
  late FakePresenter presenter;
  late FakeInterfaceSettingsStore store;

  setUp(() {
    database = openTestDatabase();
    alarms = FakeAlarmScheduler()..exactAllowed = false;
    presenter = FakePresenter();
    store = FakeInterfaceSettingsStore();
  });

  tearDown(() => closeTestDatabase(database));

  List<Override> overrides({bool onboardingDone = false}) => [
    ...screenOverrides(database, sampleNow),
    alarmSchedulerProvider.overrideWithValue(alarms),
    notificationPresenterProvider.overrideWithValue(presenter),
    interfaceSettingsStoreProvider.overrideWithValue(store),
    initialInterfaceSettingsProvider.overrideWithValue(
      InterfaceSettings(onboardingDone: onboardingDone),
    ),
  ];

  Future<void> pumpApp(
    WidgetTester tester, {
    bool onboardingDone = false,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = phoneSize;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(onboardingDone: onboardingDone),
        child: const AlambicApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testScreen('the first launch opens on the welcome screens', (tester) async {
    await pumpApp(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(MainShell), findsNothing);
  });

  testScreen('a launch after the onboarding opens on the tabs', (tester) async {
    await pumpApp(tester, onboardingDone: true);
    expect(find.byType(MainShell), findsOneWidget);
  });

  /// The sample cards are read from the assets.
  Future<void> waitForSampleCards(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> reachPermissions(WidgetTester tester) async {
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
    await waitForSampleCards(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
  }

  Future<void> reachSampleGroup(WidgetTester tester) async {
    await reachPermissions(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingAllowNotifications));
  }

  /// Ends the onboarding with [button], once the group is stored.
  Future<void> finishWith(WidgetTester tester, String button) async {
    await tester.tap(find.text(button));
    for (var wait = 0; wait < 100 && !store.saved.onboardingDone; wait++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<List<String>> groupNames(WidgetTester tester) async {
    final groups = await tester.runAsync(
      () => GroupRepository(database).watchAll().first,
    );
    return [for (final group in groups!) group.name];
  }

  testScreen('going through the four screens asks the permissions, creates '
      'the sample group, then opens it', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
    await waitForSampleCards(tester);
    expect(find.text(l10n.onboardingDistillTitle), findsOneWidget);
    expect(find.text('197 CARDS, ONE A DAY'), findsOneWidget);
    await tapAndSettle(tester, find.text(l10n.onboardingNext));

    await tapAndSettle(tester, find.text(l10n.onboardingAllowNotifications));
    expect(presenter.notificationPermissionRequests, 1);
    expect(alarms.permissionRequests, 1);

    expect(find.text('Capitals · World'), findsOneWidget);
    expect(find.text('197 cards'), findsOneWidget);
    expect(find.text(l10n.onboardingSampleBody(197)), findsOneWidget);
    await finishWith(tester, l10n.onboardingGetStarted);

    expect(await groupNames(tester), ['Capitals · World']);
    final cards = await tester.runAsync(
      () => CardRepository(database).getAll(),
    );
    expect(cards, hasLength(197));
    expect(cards!.every((card) => card.isPending), isTrue);
    expect(store.saved.onboardingDone, isTrue);
    expect(find.byType(GroupDetailScreen), findsOneWidget);
  });

  testScreen('"Skip" opens the tabs without creating the sample group', (
    tester,
  ) async {
    await pumpApp(tester);
    await reachSampleGroup(tester);
    await finishWith(tester, l10n.onboardingSkip);

    expect(await groupNames(tester), isEmpty);
    expect(store.saved.onboardingDone, isTrue);
    expect(find.byType(MainShell), findsOneWidget);
    expect(find.byType(GroupDetailScreen), findsNothing);
  });

  testScreen('"Skip" on the first screen ends the onboarding as well', (
    tester,
  ) async {
    await pumpApp(tester);
    await finishWith(tester, l10n.onboardingSkip);

    expect(await groupNames(tester), isEmpty);
    expect(store.saved.onboardingDone, isTrue);
    expect(presenter.notificationPermissionRequests, 0);
    expect(find.byType(MainShell), findsOneWidget);
  });

  testScreen('exact alarms already allowed, the system page is not opened', (
    tester,
  ) async {
    alarms.exactAllowed = true;
    await pumpApp(tester);
    await reachPermissions(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingAllowNotifications));

    expect(presenter.notificationPermissionRequests, 1);
    expect(alarms.permissionRequests, 0);
    expect(find.text(l10n.onboardingSampleTitle), findsOneWidget);
  });

  testScreen('"Back" returns to the previous screen, absent on the first', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byTooltip('Back'), findsNothing);
    await reachPermissions(tester);
    expect(find.text(l10n.onboardingPermissionsTitle), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Back'));
    expect(find.text(l10n.onboardingDistillTitle), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Back'));
    expect(find.text(l10n.onboardingWelcomeTitle), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
  });

  testScreen('"Test notification" shows a card notification at once, after '
      'asking for notifications', (tester) async {
    await pumpApp(tester);
    await reachPermissions(tester);
    await tapAndSettle(tester, find.text(l10n.testNotification));

    expect(presenter.notificationPermissionRequests, 1);
    expect(presenter.testPrompt, (isRevealed: false, alert: true));
    expect(presenter.prompts, isEmpty);
    expect(find.text(l10n.onboardingPermissionsTitle), findsOneWidget);
  });

  testScreen('notifications refused, "Test notification" shows nothing', (
    tester,
  ) async {
    presenter.notificationsAllowed = false;
    await pumpApp(tester);
    await reachPermissions(tester);
    await tapAndSettle(tester, find.text(l10n.testNotification));

    expect(presenter.testPrompt, isNull);
  });

  testScreen('in French, the sample group is named in French', (tester) async {
    await pumpApp(tester, locale: const Locale('fr'));
    await tapAndSettle(tester, find.text('Suivant'));
    await waitForSampleCards(tester);
    await tapAndSettle(tester, find.text('Suivant'));
    await tapAndSettle(tester, find.text('Autoriser les notifications'));
    await finishWith(tester, 'Ouvrir le groupe');

    expect(await groupNames(tester), ['Capitales · Monde']);
    final cards = await tester.runAsync(
      () => CardRepository(database).getAll(),
    );
    expect(cards!.map((card) => card.backText), contains('Kaboul'));
  });

  testScreen('the sample group is created once: a later launch, even after '
      'its deletion, does not create it again', (tester) async {
    await pumpApp(tester);
    await reachSampleGroup(tester);
    await finishWith(tester, l10n.onboardingGetStarted);
    final groupId = (await tester.runAsync(
      () => GroupRepository(database).watchAll().first,
    ))!.single.id;
    await tester.runAsync(
      () => SampleServices(
        database,
        FixedClock(sampleNow),
      ).groups.delete(groupId),
    );

    // A new launch: the group page "Get started" opened is gone with the app.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, onboardingDone: store.saved.onboardingDone);
    expect(find.byType(MainShell), findsOneWidget);
    expect(await groupNames(tester), isEmpty);
  });

  testScreen('replayed, "Get started" opens the group already named like the '
      'sample group instead of creating it again', (tester) async {
    final existingId = (await tester.runAsync(
      () => SampleServices(
        database,
        FixedClock(sampleNow),
      ).groups.create('Capitals · World'),
    ))!;
    await pumpApp(tester);
    await reachSampleGroup(tester);
    await finishWith(tester, l10n.onboardingGetStarted);

    expect(await groupNames(tester), ['Capitals · World']);
    final cards = await tester.runAsync(
      () => CardRepository(database).getAll(),
    );
    expect(cards, isEmpty);
    expect(
      tester.widget<GroupDetailScreen>(find.byType(GroupDetailScreen)).groupId,
      existingId,
    );
  });

  testScreen('the welcome screens', (tester) async {
    await pumpScreen(tester, const OnboardingScreen(), overrides: overrides());
    expect(find.text(l10n.onboardingWelcomeTitle), findsOneWidget);
    await captureShot(
      tester,
      find.byType(OnboardingScreen),
      'onboarding_welcome',
    );
    await expectNoOverflow(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
    await waitForSampleCards(tester);
    expect(find.text(l10n.onboardingDistillTitle), findsOneWidget);
    await captureShot(
      tester,
      find.byType(OnboardingScreen),
      'onboarding_distillation',
    );
    await expectNoOverflow(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
    expect(find.text(l10n.onboardingPermissionsTitle), findsOneWidget);
    await captureShot(
      tester,
      find.byType(OnboardingScreen),
      'onboarding_permissions',
    );
    await expectNoOverflow(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingAllowNotifications));
    expect(find.text(l10n.onboardingSampleTitle), findsOneWidget);
    await captureShot(
      tester,
      find.byType(OnboardingScreen),
      'onboarding_sample_group',
    );
    await expectNoOverflow(tester);
  });

  testScreen('the reminders screen in French', (tester) async {
    await pumpScreen(
      tester,
      const OnboardingScreen(),
      locale: const Locale('fr'),
      overrides: overrides(),
    );
    await tapAndSettle(tester, find.text('Suivant'));
    await waitForSampleCards(tester);
    await tapAndSettle(tester, find.text('Suivant'));
    expect(find.text('Tu révises depuis la notification.'), findsOneWidget);
    await captureShot(
      tester,
      find.byType(OnboardingScreen),
      'onboarding_permissions_french',
    );
    await expectNoOverflow(tester);
  });

  testScreen('the reminders screen shows the saved time and flags a time in '
      'the quiet hours', (tester) async {
    await tester.runAsync(() async {
      final repository = NotificationSettingsRepository(database);
      await repository.saveGuards(
        NotificationGuards.defaults.copyWith(quietHoursEnabled: true),
      );
      await repository.saveReminderSettings(
        ReminderSettings.defaults.copyWith(fixedTime: const ClockTime(7, 0)),
      );
    });
    await pumpScreen(tester, const OnboardingScreen(), overrides: overrides());
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
    await waitForSampleCards(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
    expect(find.text('07:00'), findsOneWidget);
    expect(
      find.text('07:00 falls in Do not disturb: reminders arrive at 08:00.'),
      findsOneWidget,
    );
    await captureShot(
      tester,
      find.byType(OnboardingScreen),
      'onboarding_quiet_warning',
    );
    await expectNoOverflow(tester);
  });

  testScreen('the welcome screen in dark theme', (tester) async {
    await pumpScreen(
      tester,
      const OnboardingScreen(),
      brightness: Brightness.dark,
      overrides: overrides(),
    );
    expect(find.text(l10n.onboardingWelcomeTitle), findsOneWidget);
    await captureShot(
      tester,
      find.byType(OnboardingScreen),
      'onboarding_welcome_dark',
    );
    await expectNoOverflow(tester);
  });
}
