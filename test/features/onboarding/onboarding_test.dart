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
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/notification_settings_repository.dart';
import 'package:alambic/domain/notifications/notification_guards.dart';
import 'package:alambic/domain/notifications/notification_time_settings.dart';
import 'package:alambic/domain/scheduling/clock_time.dart';
import 'package:alambic/features/onboarding/onboarding_screen.dart';

import '../../support/fake_interface_settings_store.dart';
import '../../support/fake_notifications.dart';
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

  /// The ready-to-use group cards are read from the assets.
  Future<void> waitForReadyGroupCards(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> reachPermissions(WidgetTester tester) async {
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
    await waitForReadyGroupCards(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
  }

  /// Ends the onboarding with [button], once the preference is saved. "New",
  /// pointed out, rings until touched: the tabs never settle, so this waits
  /// for the pointer to have arrived.
  Future<void> finishWith(WidgetTester tester, String button) async {
    await tester.tap(find.text(button));
    for (var wait = 0; wait < 100 && !store.saved.onboardingDone; wait++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<List<String>> groupNames(WidgetTester tester) async {
    final groups = await tester.runAsync(
      () => GroupRepository(database).watchAll().first,
    );
    return [for (final group in groups!) group.name];
  }

  testScreen('going through the three screens asks the permissions, creates '
      'no group, then points out "New" in the Groups tab', (tester) async {
    await pumpApp(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
    await waitForReadyGroupCards(tester);
    expect(find.text(l10n.onboardingDistillTitle), findsOneWidget);
    expect(find.text('196 CARDS, ONE A DAY'), findsOneWidget);
    await tapAndSettle(tester, find.text(l10n.onboardingNext));

    await finishWith(tester, l10n.onboardingAllowNotifications);
    expect(presenter.notificationPermissionRequests, 1);
    expect(alarms.permissionRequests, 1);
    expect(store.saved.onboardingDone, isTrue);
    expect(await groupNames(tester), isEmpty);
    expect(find.byType(MainShell), findsOneWidget);
    expect(find.text(l10n.groupsNewTour), findsOneWidget);
    await captureShot(tester, find.byType(Navigator).first, 'groups_new_tour');

    await tapAndSettle(tester, find.text(l10n.commonNew));
    expect(find.text(l10n.groupsNewTour), findsNothing);
    expect(find.text(l10n.newGroupTitle), findsOneWidget);
    expect(find.text(l10n.newGroupReady), findsOneWidget);
  });

  testScreen('touched elsewhere, the pointer on "New" goes away without '
      'opening it', (tester) async {
    await pumpApp(tester);
    await reachPermissions(tester);
    await finishWith(tester, l10n.onboardingAllowNotifications);

    await tapAndSettle(tester, find.text(l10n.groupsNewTour));
    expect(find.text(l10n.groupsNewTour), findsNothing);
    expect(find.text(l10n.newGroupTitle), findsNothing);
    expect(find.text(l10n.commonNew), findsOneWidget);
  });

  testScreen('"Skip" opens Home, without pointing out "New"', (tester) async {
    await pumpApp(tester);
    await reachPermissions(tester);
    await finishWith(tester, l10n.onboardingSkip);

    expect(await groupNames(tester), isEmpty);
    expect(store.saved.onboardingDone, isTrue);
    expect(find.byType(MainShell), findsOneWidget);
    expect(find.text(l10n.groupsNewTour), findsNothing);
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
    await finishWith(tester, l10n.onboardingAllowNotifications);

    expect(presenter.notificationPermissionRequests, 1);
    expect(alarms.permissionRequests, 0);
    expect(find.byType(MainShell), findsOneWidget);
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

  Future<void> swipe(WidgetTester tester, double dx) async {
    await tester.drag(find.byType(PageView), Offset(dx, 0));
    await tester.pumpAndSettle();
  }

  testScreen('a swipe moves to the next screen or back to the previous one', (
    tester,
  ) async {
    await pumpApp(tester);
    await swipe(tester, -300);
    await waitForReadyGroupCards(tester);
    expect(find.text(l10n.onboardingDistillTitle), findsOneWidget);
    await swipe(tester, -300);
    expect(find.text(l10n.onboardingPermissionsTitle), findsOneWidget);
    expect(find.text(l10n.onboardingAllowNotifications), findsOneWidget);

    await swipe(tester, 300);
    expect(find.text(l10n.onboardingDistillTitle), findsOneWidget);
    expect(find.text(l10n.onboardingNext), findsOneWidget);
    await swipe(tester, 300);
    expect(find.text(l10n.onboardingWelcomeTitle), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
  });

  testScreen('a swipe past the first or the last screen does nothing', (
    tester,
  ) async {
    await pumpApp(tester);
    await swipe(tester, 300);
    expect(find.text(l10n.onboardingWelcomeTitle), findsOneWidget);

    await reachPermissions(tester);
    await swipe(tester, -300);
    expect(find.text(l10n.onboardingPermissionsTitle), findsOneWidget);
    expect(store.saved.onboardingDone, isFalse);
    expect(presenter.notificationPermissionRequests, 0);
    expect(find.byType(MainShell), findsNothing);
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
    await waitForReadyGroupCards(tester);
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
  });

  testScreen('the reminders screen in French', (tester) async {
    await pumpScreen(
      tester,
      const OnboardingScreen(),
      locale: const Locale('fr'),
      overrides: overrides(),
    );
    await tapAndSettle(tester, find.text('Suivant'));
    await waitForReadyGroupCards(tester);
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
      await repository.saveNotificationTimeSettings(
        NotificationTimeSettings.defaults.copyWith(
          fixedTime: const ClockTime(7, 0),
        ),
      );
    });
    await pumpScreen(tester, const OnboardingScreen(), overrides: overrides());
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
    await waitForReadyGroupCards(tester);
    await tapAndSettle(tester, find.text(l10n.onboardingNext));
    expect(find.text('07:00'), findsOneWidget);
    expect(
      find.text(
        '07:00 falls in Do not disturb: notifications arrive at 08:00.',
      ),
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
