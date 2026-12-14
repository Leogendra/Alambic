import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/app/widgets/choice_tile.dart';
import 'package:alambic/data/data_providers.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/notification_settings_repository.dart';
import 'package:alambic/data/repositories/review_schedule_repository.dart';
import 'package:alambic/app/formatting/interval_labels.dart';
import 'package:alambic/domain/review_schedules/built_in_review_schedule_key.dart';
import 'package:alambic/domain/review_schedules/interval_unit.dart';
import 'package:alambic/domain/review_schedules/review_schedule_interval.dart';
import 'package:alambic/features/review_schedules/review_schedule_editor_screen.dart';
import 'package:alambic/features/review_schedules/review_schedules_screen.dart';

import '../../support/sample_data.dart';
import '../../support/screen_harness.dart';
import '../../support/test_database.dart';
import '../../support/test_screen.dart';

void main() {
  late AlambicDatabase database;

  setUp(() => database = openTestDatabase());
  tearDown(() => closeTestDatabase(database));

  for (final (brightness, suffix) in [
    (Brightness.light, ''),
    (Brightness.dark, '_dark'),
  ]) {
    testScreen('review schedules list, ${brightness.name} theme', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const ReviewSchedulesScreen(),
        brightness: brightness,
        overrides: [databaseProvider.overrideWithValue(database)],
      );
      expect(find.text('Default'), findsOneWidget);
      expect(find.text('Make default'), findsOneWidget);
      expect(find.text('When missed: one step back'), findsNWidgets(2));
      await captureShot(
        tester,
        find.byType(ReviewSchedulesScreen),
        'review_schedules_list$suffix',
      );
      await expectNoOverflow(tester);
    });
  }

  testScreen(
    'the smoothing of the due dates is turned on above the review schedules',
    (tester) async {
      await pumpScreen(
        tester,
        const ReviewSchedulesScreen(),
        overrides: screenOverrides(database, sampleNow),
      );
      expect(find.text(l10n.guardsSmoothDueDates), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.byType(Switch));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      final guards = await tester.runAsync(
        () => NotificationSettingsRepository(database).loadGuards(),
      );
      expect(guards!.smoothDueDates, isTrue);
    },
  );

  testScreen('"Make default" makes a review schedule the global one', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ReviewSchedulesScreen(),
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    await tester.tap(
      find.widgetWithText(OutlinedButton, l10n.reviewScheduleMakeDefault),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    final catalog = await tester.runAsync(
      () => ReviewScheduleRepository(database).loadCatalog(),
    );
    expect(
      catalog!.globalReviewSchedule.builtInKey,
      BuiltInReviewScheduleKey.intensive,
    );
  });

  testScreen('the tile menu duplicates a review schedule', (tester) async {
    await pumpScreen(
      tester,
      const ReviewSchedulesScreen(),
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    await tester.tap(find.byTooltip('Actions for Intensive'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.reviewScheduleDuplicate));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    final reviewSchedules = await tester.runAsync(
      () => ReviewScheduleRepository(database).watchAll().first,
    );
    expect(reviewSchedules!.map((reviewSchedule) => reviewSchedule.name), [
      'Standard',
      'Intensive',
      'Intensive (copy)',
    ]);
  });

  testScreen(
    'the tile menu deletes a review schedule after saying who uses it',
    (tester) async {
      await tester.runAsync(() async {
        final groups = GroupRepository(database);
        final catalog = await ReviewScheduleRepository(database).loadCatalog();
        final intensiveId = catalog.reviewSchedulesById.values
            .firstWhere(
              (reviewSchedule) =>
                  reviewSchedule.builtInKey ==
                  BuiltInReviewScheduleKey.intensive,
            )
            .id;
        for (final name in ['Capitals', 'Spanish']) {
          final groupId = await groups.create(name, DateTime(2026, 11, 10));
          await groups.setReviewSchedule(groupId, intensiveId);
        }
      });
      await pumpScreen(
        tester,
        const ReviewSchedulesScreen(),
        overrides: [databaseProvider.overrideWithValue(database)],
      );
      await tester.tap(find.byTooltip('Actions for Standard'));
      await tester.pumpAndSettle();
      expect(find.text('Duplicate'), findsOneWidget);
      expect(find.text('Delete'), findsNothing);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Actions for Intensive'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.commonDelete));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      expect(find.text('Delete "Intensive"?'), findsOneWidget);
      expect(
        find.text(
          '2 groups use it: they will move to the default schedule, Standard, '
          'keeping their steps and due dates.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, l10n.commonDelete));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      final reviewSchedules = await tester.runAsync(
        () => ReviewScheduleRepository(database).watchAll().first,
      );
      expect(reviewSchedules!.map((reviewSchedule) => reviewSchedule.name), [
        'Standard',
      ]);
    },
  );

  for (final (brightness, suffix) in [
    (Brightness.light, ''),
    (Brightness.dark, '_dark'),
  ]) {
    testScreen('review schedule editor on Standard, ${brightness.name} theme', (
      tester,
    ) async {
      final standard = await tester.runAsync(
        () async => (await ReviewScheduleRepository(
          database,
        ).loadCatalog()).globalReviewSchedule,
      );
      await pumpScreen(
        tester,
        ReviewScheduleEditorScreen(initialReviewSchedule: standard!),
        brightness: brightness,
        overrides: [databaseProvider.overrideWithValue(database)],
      );
      expect(find.text('Standard'), findsNWidgets(2));
      await tester.ensureVisible(find.text(l10n.reviewScheduleFailureStay));
      expect(
        find.text(l10n.reviewScheduleFailureStepBackEffect),
        findsOneWidget,
      );
      await captureShot(
        tester,
        find.byType(ReviewScheduleEditorScreen),
        'review_schedule_editor$suffix',
      );
      await expectNoOverflow(tester);
    });
  }

  testScreen('a step added in the editor lands in order on the timeline', (
    tester,
  ) async {
    final standard = await tester.runAsync(
      () async => (await ReviewScheduleRepository(
        database,
      ).loadCatalog()).globalReviewSchedule,
    );
    await pumpScreen(
      tester,
      ReviewScheduleEditorScreen(initialReviewSchedule: standard!),
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    final addStep = find.widgetWithText(
      ActionChip,
      l10n.reviewScheduleEditorAddStep,
    );
    await tester.ensureVisible(addStep);
    await tester.tap(addStep);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '3');
    await tester.tap(find.text(l10n.commonAdd));
    await tester.pumpAndSettle();
    double top(ReviewScheduleInterval step) =>
        tester.getTopLeft(find.text(l10n.intervalLabel(step))).dy;
    const twoDays = ReviewScheduleInterval(2, IntervalUnit.day);
    const threeDays = ReviewScheduleInterval(3, IntervalUnit.day);
    const oneWeek = ReviewScheduleInterval(1, IntervalUnit.week);
    expect(top(twoDays), lessThan(top(threeDays)));
    expect(top(threeDays), lessThan(top(oneWeek)));
  });

  testScreen('a step removed in the editor leaves the others in order', (
    tester,
  ) async {
    final standard = await tester.runAsync(
      () async => (await ReviewScheduleRepository(
        database,
      ).loadCatalog()).globalReviewSchedule,
    );
    await pumpScreen(
      tester,
      ReviewScheduleEditorScreen(initialReviewSchedule: standard!),
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    await tester.tap(find.byTooltip(l10n.reviewScheduleEditorRemoveStep).first);
    await tester.pump();
    expect(
      find.text(
        l10n.intervalLabel(const ReviewScheduleInterval(1, IntervalUnit.day)),
      ),
      findsNothing,
    );
    expect(
      find.byTooltip(l10n.reviewScheduleEditorRemoveStep),
      findsNWidgets(5),
    );
  });

  testScreen('the failure tiles are ordered and say their effect', (
    tester,
  ) async {
    final standard = await tester.runAsync(
      () async => (await ReviewScheduleRepository(
        database,
      ).loadCatalog()).globalReviewSchedule,
    );
    await pumpScreen(
      tester,
      ReviewScheduleEditorScreen(initialReviewSchedule: standard!),
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    for (final label in [
      l10n.reviewScheduleFailureRestart,
      l10n.reviewScheduleFailureStepBack,
      l10n.reviewScheduleFailureStay,
    ]) {
      await tester.ensureVisible(find.text(label));
    }
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(
      top(l10n.reviewScheduleFailureRestart),
      lessThan(top(l10n.reviewScheduleFailureStepBack)),
    );
    expect(
      top(l10n.reviewScheduleFailureStepBack),
      lessThan(top(l10n.reviewScheduleFailureStay)),
    );
    expect(find.text(l10n.reviewScheduleFailureStepBackEffect), findsOneWidget);
    expect(find.text(l10n.reviewScheduleFailureRestartEffect), findsOneWidget);
    expect(find.text(l10n.reviewScheduleFailureStayEffect), findsOneWidget);
  });

  testScreen('a failure tile selects its behaviour in the draft', (
    tester,
  ) async {
    final standard = await tester.runAsync(
      () async => (await ReviewScheduleRepository(
        database,
      ).loadCatalog()).globalReviewSchedule,
    );
    await pumpScreen(
      tester,
      ReviewScheduleEditorScreen(initialReviewSchedule: standard!),
      overrides: [databaseProvider.overrideWithValue(database)],
    );
    Finder tile(String label) =>
        find.ancestor(of: find.text(label), matching: find.byType(ChoiceTile));
    bool isSelected(String label) =>
        tester.widget<ChoiceTile>(tile(label)).isSelected;
    expect(isSelected(l10n.reviewScheduleFailureStepBack), isTrue);
    await tester.ensureVisible(find.text(l10n.reviewScheduleFailureStay));
    await tester.tap(find.text(l10n.reviewScheduleFailureStay));
    await tester.pump();
    expect(isSelected(l10n.reviewScheduleFailureStay), isTrue);
    expect(isSelected(l10n.reviewScheduleFailureStepBack), isFalse);
  });
}
