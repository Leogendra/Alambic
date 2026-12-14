import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/application/notifications/notification_providers.dart';
import 'package:alambic/application/randomness.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/distillation_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/review_schedule_repository.dart';
import 'package:alambic/domain/review_schedules/built_in_review_schedules.dart';
import 'package:alambic/domain/groups/after_last_step.dart';
import 'package:alambic/domain/groups/card_group.dart';
import 'package:alambic/domain/groups/remanence_interval.dart';
import 'package:alambic/domain/distillation/distillation_settings.dart';
import 'package:alambic/app/formatting/interval_labels.dart';
import 'package:alambic/app/widgets/interval_chip.dart';
import 'package:alambic/app/widgets/notification_drop.dart';
import 'package:alambic/features/distillation/distill_screen.dart';
import 'package:alambic/features/groups/group_detail_screen.dart';
import 'package:alambic/features/home/home_screen.dart';
import 'package:alambic/features/review_schedules/review_schedule_editor_screen.dart';

import '../../support/fake_notifications.dart';
import '../../support/fixed_clock.dart';
import '../../support/fixed_random.dart';
import '../../support/screen_harness.dart';
import '../../support/sample_data.dart';
import '../../support/test_database.dart';
import '../../support/test_screen.dart';

void main() {
  late AlambicDatabase database;
  late int japaneseId;

  setUp(() => database = openTestDatabase());
  tearDown(() => closeTestDatabase(database));

  /// Sample data, and a "Japanese" group of six cards distilled one card a
  /// day, activated at 9am unless [activate] is false.
  Future<void> seed(
    WidgetTester tester, {
    bool activate = true,
    bool withSamples = true,
  }) async {
    await tester.runAsync(() async {
      final samples = SampleServices(database, FixedClock(sampleNow));
      if (withSamples) {
        await seedSampleData(samples);
      }
      japaneseId = await samples.groups.create('Japanese');
      for (final (word, meaning) in [
        ('neko', 'cat'),
        ('inu', 'dog'),
        ('tori', 'bird'),
        ('sakana', 'fish'),
        ('uma', 'horse'),
        ('ushi', 'cow'),
      ]) {
        await samples.card(word, meaning, groupId: japaneseId);
      }
      if (activate) {
        await samples.distillations.activate(
          japaneseId,
          const DistillationSettings(prioritizeReviews: true),
        );
      }
    });
  }

  testScreen('activating a distillation', (tester) async {
    await seed(tester, activate: false);
    await pumpScreen(
      tester,
      DistillScreen(groupId: japaneseId),
      overrides: screenOverrides(database, sampleNow),
    );
    final estimate = find.text('6 cards · last one arrives around November 15');
    await tester.scrollUntilVisible(estimate, 200);
    expect(estimate, findsOne);
    await captureShot(tester, find.byType(DistillScreen), 'distill_activate');
    await expectNoOverflow(tester);
  });

  testScreen('during the global pause, the waiting cards instead of an '
      'estimate', (tester) async {
    await seed(tester, activate: false);
    await tester.runAsync(
      () => SampleServices(
        database,
        FixedClock(sampleNow),
      ).distillations.pauseAll(),
    );
    await pumpScreen(
      tester,
      DistillScreen(groupId: japaneseId),
      overrides: screenOverrides(database, sampleNow),
    );
    final waiting = find.text('6 cards waiting · paused', findRichText: true);
    await tester.scrollUntilVisible(waiting, 200);
    expect(waiting, findsOne);
  });

  testScreen('distillation followed on the group page', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: japaneseId),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.textContaining('cards waiting'), findsNothing);
    expect(find.textContaining('a day'), findsOneWidget);
    await captureShot(
      tester,
      find.byType(GroupDetailScreen),
      'group_distillation',
    );
    await expectNoOverflow(tester);
  });

  testScreen('new cards on the home timeline', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      const Scaffold(body: SafeArea(child: HomeScreen())),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.text('Japanese 1'), findsNWidgets(4));
    await captureShot(tester, find.byType(HomeScreen), 'home_distillation');
    await expectNoOverflow(tester);
  });

  /// Lets the database work, as a tap on a button runs on it, then the screen
  /// follows.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<CardGroup> japanese(WidgetTester tester) async => (await tester
      .runAsync(() => GroupRepository(database).find(japaneseId)))!;

  testScreen('the review schedule of the group shows its reminders', (
    tester,
  ) async {
    await seed(tester, activate: false);
    await pumpScreen(
      tester,
      DistillScreen(groupId: japaneseId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.ensureVisible(find.text(l10n.reviewScheduleEdit));
    expect(find.text('Standard'), findsOne);
    expect(find.text('Default'), findsNothing);
    for (final step in BuiltInReviewSchedules.standard.intervals) {
      expect(
        find.descendant(
          of: find.byType(IntervalChip),
          matching: find.text(l10n.intervalLabel(step)),
        ),
        findsOne,
      );
    }
    expect(find.text('When missed: one step back'), findsOne);
    await captureShot(
      tester,
      find.byType(DistillScreen),
      'distill_review_schedule',
    );
    await expectNoOverflow(tester);
  });

  testScreen('"Edit" opens the editor of the review schedule', (tester) async {
    await seed(tester, activate: false);
    await pumpScreen(
      tester,
      DistillScreen(groupId: japaneseId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.ensureVisible(find.text(l10n.reviewScheduleEdit));
    await tester.tap(find.text(l10n.reviewScheduleEdit));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScheduleEditorScreen), findsOne);
  });

  testScreen('another review schedule is chosen from the screen', (
    tester,
  ) async {
    await seed(tester, activate: false);
    await pumpScreen(
      tester,
      DistillScreen(groupId: japaneseId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.ensureVisible(find.text('Standard'));
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Intensive'));
    await settle(tester);
    final catalog = await tester.runAsync(
      () => ReviewScheduleRepository(database).loadCatalog(),
    );
    expect(
      (await japanese(tester)).reviewScheduleId,
      isNot(catalog!.globalReviewScheduleId),
    );
    expect(find.text('Intensive'), findsOne);
    expect(find.text('Default'), findsNothing);
    expect(
      find.text(
        l10n.intervalLabel(BuiltInReviewSchedules.intensive.intervals.first),
      ),
      findsOne,
    );
  });

  testScreen('a new review schedule is created and followed by the group', (
    tester,
  ) async {
    await seed(tester, activate: false);
    await pumpScreen(
      tester,
      DistillScreen(groupId: japaneseId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.ensureVisible(find.text('Standard'));
    await tester.tap(find.text('Standard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.reviewSchedulesNew));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewScheduleEditorScreen), findsOne);
    await tester.tap(find.text(l10n.commonSave));
    await settle(tester);
    expect(find.byType(ReviewScheduleEditorScreen), findsNothing);
    final catalog = await tester.runAsync(
      () => ReviewScheduleRepository(database).loadCatalog(),
    );
    expect(
      catalog!.reviewScheduleForGroup(japaneseId).name,
      l10n.reviewScheduleNewName,
    );
    expect(
      catalog.groupReviewScheduleIds[japaneseId],
      isNot(catalog.globalReviewScheduleId),
    );
    expect(find.text('Default'), findsNothing);
  });

  testScreen('the end of sequence is set from the screen, at once', (
    tester,
  ) async {
    await seed(tester, activate: false);
    await tester.runAsync(
      () =>
          GroupRepository(database)
              .setAfterLastStep(japaneseId, AfterLastStep.remanence),
    );
    await pumpScreen(
      tester,
      DistillScreen(groupId: japaneseId),
      overrides: screenOverrides(database, sampleNow),
    );
    Future<CardGroup> tapThenRead(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await settle(tester);
      return japanese(tester);
    }

    expect(
      find.text(
        'The card stays in the cycle and always comes back after 6 mo.',
      ),
      findsOneWidget,
    );
    var group = await tapThenRead(find.text(l10n.intervalYears(1)));
    expect(group.remanenceInterval, RemanenceInterval.oneYear);
    expect(
      find.text(
        'The card stays in the cycle and always comes back after 1 yr.',
      ),
      findsOneWidget,
    );
    group = await tapThenRead(find.text(l10n.groupAcquired));
    expect(group.afterLastStep, AfterLastStep.acquired);
    expect(find.text('Comes back every'), findsNothing);
    expect(
      find.text(
        'Once the last step is passed, the card is learned: it never comes '
        'back.',
      ),
      findsOneWidget,
    );
  });

  testScreen('activates the distillation from the screen, after asking for '
      'notifications', (tester) async {
    await seed(tester, activate: false);
    final presenter = FakePresenter();
    await pumpScreen(
      tester,
      DistillScreen(groupId: japaneseId),
      overrides: [
        ...screenOverrides(database, sampleNow),
        notificationPresenterProvider.overrideWithValue(presenter),
        alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
        plannedAlarmStoreProvider.overrideWithValue(InMemoryAlarmStore()),
      ],
    );
    await tester.tap(find.byTooltip(l10n.distillMoreCards));
    await tester.pumpAndSettle();
    final estimate = find.text('6 cards · last one arrives around November 12');
    await tester.scrollUntilVisible(estimate, 200);
    expect(estimate, findsOne);
    await tester.ensureVisible(find.text(l10n.distillActivate));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.distillActivate));
    await settle(tester);
    expect(presenter.notificationPermissionRequests, 1);
    final distillations = await tester.runAsync(
      () => DistillationRepository(database).getAll(),
    );
    expect(distillations!.single.groupId, japaneseId);
    expect(distillations.single.cardsPerBatch, 2);
    expect(find.byType(DistillScreen), findsNothing);
  });

  testScreen('notifications refused, activates the distillation all the '
      'same', (tester) async {
    await seed(tester, activate: false);
    final presenter = FakePresenter()..notificationsAllowed = false;
    await pumpScreen(
      tester,
      DistillScreen(groupId: japaneseId),
      overrides: [
        ...screenOverrides(database, sampleNow),
        notificationPresenterProvider.overrideWithValue(presenter),
      ],
    );
    await tester.scrollUntilVisible(find.text(l10n.distillActivate), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.distillActivate));
    await tester.pumpAndSettle();
    expect(presenter.notificationPermissionRequests, 1);
    final distillations = await tester.runAsync(
      () => DistillationRepository(database).getAll(),
    );
    expect(distillations!.single.groupId, japaneseId);
    expect(find.byType(DistillScreen), findsNothing);
  });

  /// Opens "Distill" from the group page of Japanese at [now] and taps
  /// "Start distilling", with notifications allowed unless [allowed] is false.
  /// Only the cards of Japanese exist, so that its first card is the only
  /// one due.
  Future<FakePresenter> startDistilling(
    WidgetTester tester,
    DateTime now, {
    bool allowed = true,
  }) async {
    await seed(tester, activate: false, withSamples: false);
    final presenter = FakePresenter()..notificationsAllowed = allowed;
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: japaneseId),
      overrides: [
        ...screenOverrides(database, now),
        notificationPresenterProvider.overrideWithValue(presenter),
        alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
        plannedAlarmStoreProvider.overrideWithValue(InMemoryAlarmStore()),
        randomProvider.overrideWithValue(FixedRandom(coin: false)),
      ],
    );
    await tester.tap(find.widgetWithText(FilledButton, l10n.distillTitle));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(l10n.distillActivate), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.distillActivate));
    // Not `settle`: it would play the banner to its end.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    return presenter;
  }

  testScreen('activating after the slot notifies the first card at once and '
      'sends a drop from the button to the top', (tester) async {
    final presenter = await startDistilling(tester, DateTime(2026, 11, 10, 14));
    expect(presenter.prompts.values.map((prompt) => prompt.prompt), ['neko']);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(DistillScreen), findsNothing);
    expect(find.byType(NotificationDrop), findsOne);
    await captureShot(
      tester,
      find.byType(Navigator),
      'distill_notification_sent',
    );
    await tester.pumpAndSettle();
    expect(find.byType(NotificationDrop), findsNothing);
  });

  testScreen('activating before the slot sends nothing', (tester) async {
    final presenter = await startDistilling(tester, sampleNow);
    expect(presenter.prompts, isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(NotificationDrop), findsNothing);
  });

  testScreen('notifications refused, activating after the slot sends '
      'nothing', (tester) async {
    final presenter = await startDistilling(
      tester,
      DateTime(2026, 11, 10, 14),
      allowed: false,
    );
    expect(presenter.prompts, isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(NotificationDrop), findsNothing);
  });

  testScreen('"Adjust" opens the current settings and saves a change at '
      'once', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: japaneseId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.tap(find.byTooltip(l10n.distillAdjustTitle));
    await tester.pumpAndSettle();
    expect(find.text('Adjust the distillation'), findsOneWidget);
    expect(find.text('1'), findsOneWidget, reason: 'one card per batch');
    await tester.tap(find.byTooltip(l10n.distillMoreCards));
    await settle(tester);
    final distillation = await tester.runAsync(
      () => DistillationRepository(database).find(japaneseId),
    );
    expect(distillation!.cardsPerBatch, 2);
    expect(find.byType(DistillScreen), findsOne);
    await tester.scrollUntilVisible(find.text(l10n.distillPause), 200);
    expect(find.text(l10n.commonSave), findsNothing);
    expect(find.text(l10n.distillActivate), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('2 cards a day'), findsOne);
  });

  /// Pauses the distillation of Japanese, at 9am on the sample day.
  Future<void> pause(WidgetTester tester) => tester.runAsync(
    () => SampleServices(
      database,
      FixedClock(sampleNow),
    ).distillations.pause(japaneseId),
  );

  testScreen('paused distillation on the group page', (tester) async {
    await seed(tester);
    await pause(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: japaneseId),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.text('Paused since Nov 10'), findsOne);
    await captureShot(
      tester,
      find.byType(GroupDetailScreen),
      'group_distillation_paused',
    );
    await expectNoOverflow(tester);
  });

  testScreen('a paused distillation resumes from its screen, at once', (
    tester,
  ) async {
    await seed(tester);
    await pause(tester);
    await pumpScreen(
      tester,
      DistillScreen(
        groupId: japaneseId,
        currentSettings: const DistillationSettings(prioritizeReviews: true),
      ),
      overrides: screenOverrides(database, sampleNow),
    );
    final paused = find.text(
      'Paused since November 10: no new card arrives, reviews go on.',
    );
    await tester.scrollUntilVisible(paused, 200);
    expect(paused, findsOne);
    await captureShot(
      tester,
      find.byType(DistillScreen),
      'distill_adjust_paused',
    );
    await expectNoOverflow(tester);
    await tester.ensureVisible(find.text(l10n.pauseResume));
    await tester.tap(find.text(l10n.pauseResume));
    // The resume runs on the database, then the screen follows it.
    for (
      var wait = 0;
      wait < 100 && find.text('Pause').evaluate().isEmpty;
      wait++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(find.text('Pause'), findsOne);
    expect(find.byType(DistillScreen), findsOne);
    final distillation = await tester.runAsync(
      () => DistillationRepository(database).find(japaneseId),
    );
    expect(distillation!.pausedAt, isNull);
  });
}
