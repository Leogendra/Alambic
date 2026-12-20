import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/app/shell/main_shell.dart';
import 'package:alambic/application/notifications/notification_providers.dart';
import 'package:alambic/application/preferences/interface_settings_providers.dart';
import 'package:alambic/application/reviews/session_item.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/preferences/interface_settings.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/review_schedule_repository.dart';
import 'package:alambic/domain/cards/card_side.dart';
import 'package:alambic/features/cards/bulk_add_screen.dart';
import 'package:alambic/features/cards/card_editor_screen.dart';
import 'package:alambic/features/cards/card_sheet_screen.dart';
import 'package:alambic/features/cards/group_picker.dart';
import 'package:alambic/domain/scheduling/step_target.dart';
import 'package:alambic/domain/groups/sequence_end.dart';
import 'package:alambic/domain/review_schedules/built_in_review_schedules.dart';
import 'package:alambic/features/cards/step_sheet.dart';
import 'package:alambic/features/distillation/distill_screen.dart';
import 'package:alambic/features/groups/group_detail_screen.dart';
import 'package:alambic/features/groups/group_settings_screen.dart';
import 'package:alambic/features/onboarding/onboarding_screen.dart';
import 'package:alambic/features/review_schedules/review_schedule_editor_screen.dart';
import 'package:alambic/features/review_schedules/review_schedule_picker.dart';
import 'package:alambic/features/review_schedules/review_schedules_screen.dart';
import 'package:alambic/features/session/session_screen.dart';
import 'package:alambic/features/settings/backup_screen.dart';
import 'package:alambic/features/settings/contact_sheet.dart';
import 'package:alambic/features/settings/display_settings_screen.dart';
import 'package:alambic/features/settings/notification_mode_screen.dart';
import 'package:alambic/features/settings/notification_settings_screen.dart';
import 'package:alambic/features/settings/notification_time_screen.dart';

import '../support/fake_interface_settings_store.dart';
import '../support/fake_notifications.dart';
import '../support/fixed_clock.dart';
import '../support/screen_harness.dart';
import '../support/sample_data.dart';
import '../support/test_database.dart';
import '../support/test_screen.dart';

/// Height of the status bar and of a three-button navigation bar, the
/// tallest of the two navigation modes.
const double statusBarHeight = 32;
const double navigationBarHeight = 48;

/// Pumps [screen] at phone size under a status bar and a navigation bar.
Future<void> pumpUnderSystemBars(
  WidgetTester tester,
  Widget screen, {
  required List<Override> overrides,
}) async {
  const padding = FakeViewPadding(
    top: statusBarHeight,
    bottom: navigationBarHeight,
  );
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  await pumpScreen(tester, screen, overrides: overrides);
}

/// Checks that no text and no tappable element shows under a system bar.
///
/// Elements outside any list are checked as they are. A list stops above
/// the navigation bar, so that nothing scrolls under it; its first element
/// must show below the status bar at the top of the list, and its last
/// element above the navigation bar at the end of the list.
Future<void> expectClearOfSystemBars(WidgetTester tester) async {
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  final statusBar = Rect.fromLTWH(0, 0, size.width, statusBarHeight);
  final navigationBar = Rect.fromLTWH(
    0,
    size.height - navigationBarHeight,
    size.width,
    navigationBarHeight,
  );
  _expectNoneUnder(tester, [statusBar, navigationBar], inList: null);
  for (final list in _verticalLists(tester)) {
    // A list inside another one is clipped by it.
    if (Scrollable.maybeOf(list.context) == null) {
      final viewport = list.context.findRenderObject()! as RenderBox;
      final area = MatrixUtils.transformRect(
        viewport.getTransformTo(null),
        Offset.zero & viewport.size,
      );
      expect(
        area.overlaps(navigationBar),
        isFalse,
        reason: 'the list at $area scrolls under $navigationBar',
      );
    }
    list.position.jumpTo(list.position.minScrollExtent);
    await tester.pumpAndSettle();
    _expectNoneUnder(tester, [statusBar], inList: list);
    list.position.jumpTo(list.position.maxScrollExtent);
    await tester.pumpAndSettle();
    _expectNoneUnder(tester, [navigationBar], inList: list);
  }
}

List<ScrollableState> _verticalLists(WidgetTester tester) => [
  for (final state in tester.stateList<ScrollableState>(
    find.byType(Scrollable),
  ))
    if (state.position.axis == Axis.vertical) state,
];

/// Checks the texts and tappable elements whose closest list is [inList]
/// (none for `null`) against [bars].
void _expectNoneUnder(
  WidgetTester tester,
  List<Rect> bars, {
  required ScrollableState? inList,
}) {
  final elements = find
      .byWidgetPredicate(_isTextOrTappable)
      .evaluate()
      .where((element) => Scrollable.maybeOf(element) == inList);
  for (final element in elements) {
    final visible = _visibleRect(element, inList);
    if (visible == null) {
      continue;
    }
    for (final bar in bars) {
      expect(
        visible.overlaps(bar),
        isFalse,
        reason: '${_describe(element.widget)} at $visible is under $bar',
      );
    }
  }
}

bool _isTextOrTappable(Widget widget) => switch (widget) {
  RichText() || EditableText() || Switch() => true,
  InkResponse(:final onTap) || GestureDetector(:final onTap) => onTap != null,
  _ => false,
};

/// The part of [element] on screen: clipped by its list, `null` when it is
/// scrolled out of view or has no size.
Rect? _visibleRect(Element element, ScrollableState? list) {
  final box = element.renderObject;
  if (box is! RenderBox || !box.hasSize || box.size.isEmpty) {
    return null;
  }
  var rect = MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
  final viewport = list?.context.findRenderObject();
  if (viewport is RenderBox) {
    rect = rect.intersect(
      MatrixUtils.transformRect(
        viewport.getTransformTo(null),
        Offset.zero & viewport.size,
      ),
    );
  }
  return rect.width > 0 && rect.height > 0 ? rect : null;
}

String _describe(Widget widget) => switch (widget) {
  RichText(:final text) => '"${text.toPlainText()}"',
  _ => widget.toStringShort(),
};

void main() {
  late AlambicDatabase database;
  late SampleServices samples;
  late int capitalsId;
  late int firstCardId;

  setUp(() => database = openTestDatabase());
  tearDown(() => closeTestDatabase(database));

  /// The ready-to-use groups, with enough cards in "Capitals" for every list to
  /// scroll.
  Future<void> seed(WidgetTester tester) => tester.runAsync(() async {
    samples = SampleServices(database, FixedClock(sampleNow));
    capitalsId = await seedSampleData(samples);
    for (var index = 1; index <= 16; index++) {
      await samples.card(
        'Country $index',
        'Capital $index',
        groupId: capitalsId,
      );
    }
    firstCardId = (await CardRepository(database).getCardsOfGroup(capitalsId))
        .first
        .id;
  });

  List<Override> overrides() => [
    ...screenOverrides(database, sampleNow),
    alarmSchedulerProvider.overrideWithValue(FakeAlarmScheduler()),
    notificationPresenterProvider.overrideWithValue(FakePresenter()),
    interfaceSettingsStoreProvider.overrideWithValue(
      FakeInterfaceSettingsStore(),
    ),
    initialInterfaceSettingsProvider.overrideWithValue(
      const InterfaceSettings(onboardingDone: true),
    ),
  ];

  Future<void> checkScreen(WidgetTester tester, Widget screen) async {
    await seed(tester);
    await pumpUnderSystemBars(tester, screen, overrides: overrides());
    await expectClearOfSystemBars(tester);
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.runAsync(() async {
      await tester.tap(finder);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
  }

  group('every tab', () {
    for (final tab in [l10n.tabHome, l10n.tabGroups, l10n.tabSettings]) {
      testScreen(tab, (tester) async {
        await seed(tester);
        await pumpUnderSystemBars(
          tester,
          const MainShell(),
          overrides: overrides(),
        );
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        await expectClearOfSystemBars(tester);
      });
    }
  });

  group('every screen', () {
    testScreen('group detail', (tester) async {
      await seed(tester);
      await pumpUnderSystemBars(
        tester,
        GroupDetailScreen(groupId: capitalsId),
        overrides: overrides(),
      );
      await expectClearOfSystemBars(tester);
    });

    testScreen('group settings', (tester) async {
      await seed(tester);
      await pumpUnderSystemBars(
        tester,
        GroupSettingsScreen(groupId: capitalsId),
        overrides: overrides(),
      );
      await expectClearOfSystemBars(tester);
    });

    testScreen('distill', (tester) async {
      await seed(tester);
      await pumpUnderSystemBars(
        tester,
        DistillScreen(groupId: capitalsId),
        overrides: overrides(),
      );
      await expectClearOfSystemBars(tester);
    });

    testScreen('card editor', (tester) async {
      await seed(tester);
      await pumpUnderSystemBars(
        tester,
        CardEditorScreen(initialGroupId: capitalsId),
        overrides: overrides(),
      );
      await expectClearOfSystemBars(tester);
    });

    testScreen('bulk add', (tester) async {
      await seed(tester);
      await pumpUnderSystemBars(
        tester,
        BulkAddScreen(initialGroupId: capitalsId),
        overrides: overrides(),
      );
      await expectClearOfSystemBars(tester);
    });

    testScreen('bulk add keeps its button above the keyboard', (tester) async {
      const keyboardHeight = 300.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboardHeight);
      await seed(tester);
      await pumpUnderSystemBars(
        tester,
        BulkAddScreen(initialGroupId: capitalsId),
        overrides: overrides(),
      );
      final button = tester.getRect(find.byType(FilledButton));
      expect(
        button.bottom,
        lessThanOrEqualTo(phoneSize.height - keyboardHeight),
      );
    });

    testScreen('card sheet', (tester) async {
      await seed(tester);
      await pumpUnderSystemBars(
        tester,
        CardSheetScreen(cardId: firstCardId),
        overrides: overrides(),
      );
      await expectClearOfSystemBars(tester);
    });

    testScreen('review_schedules', (tester) async {
      await checkScreen(tester, const ReviewSchedulesScreen());
    });

    testScreen('review schedule editor', (tester) async {
      await seed(tester);
      final standard = await tester.runAsync(
        () async => (await ReviewScheduleRepository(
          database,
        ).loadCatalog()).globalReviewSchedule,
      );
      await pumpUnderSystemBars(
        tester,
        ReviewScheduleEditorScreen(initialReviewSchedule: standard!),
        overrides: overrides(),
      );
      await expectClearOfSystemBars(tester);
    });

    testScreen('notification settings', (tester) async {
      await checkScreen(tester, const NotificationSettingsScreen());
    });

    testScreen('display settings', (tester) async {
      await checkScreen(tester, const DisplaySettingsScreen());
    });

    testScreen('backup', (tester) async {
      await checkScreen(tester, const BackupScreen());
    });

    testScreen('schedule', (tester) async {
      await checkScreen(tester, const NotificationTimeScreen());
    });

    testScreen('notification mode', (tester) async {
      await checkScreen(tester, const NotificationModeScreen());
    });

    testScreen('session, before and after the answer is shown', (tester) async {
      await seed(tester);
      await pumpUnderSystemBars(
        tester,
        SessionScreen(
          items: [SessionItem(cardId: firstCardId, askedSide: CardSide.front)],
        ),
        overrides: overrides(),
      );
      await expectClearOfSystemBars(tester);
      await tester.tap(find.text(l10n.sessionReveal));
      await tester.pumpAndSettle();
      await expectClearOfSystemBars(tester);
      await tapAndSettle(tester, find.text('Correct'));
      expect(find.text(l10n.sessionFinished), findsOneWidget);
      await expectClearOfSystemBars(tester);
    });

    testScreen('the four onboarding screens', (tester) async {
      await checkScreen(tester, const OnboardingScreen());
      for (var screen = 1; screen < 3; screen++) {
        await tester.tap(find.text(l10n.onboardingNext));
        await tester.pumpAndSettle();
        // The ready-to-use group cards are read from the assets.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        await expectClearOfSystemBars(tester);
      }
      await tapAndSettle(tester, find.text(l10n.onboardingAllowNotifications));
      await expectClearOfSystemBars(tester);
    });
  });

  group('every sheet', () {
    /// A page with a single button that opens a sheet.
    Future<void> openSheet(
      WidgetTester tester,
      Future<void> Function(BuildContext context) open,
    ) async {
      await seed(tester);
      await pumpUnderSystemBars(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () => open(context),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
        overrides: overrides(),
      );
      await tapAndSettle(tester, find.text('Open'));
    }

    testScreen('review schedule picker', (tester) async {
      await openSheet(tester, (context) async {
        final catalog = await ReviewScheduleRepository(database).loadCatalog();
        if (context.mounted) {
          await showReviewSchedulePicker(
            context,
            reviewSchedules: catalog.reviewSchedulesById.values.toList(),
            selectedReviewScheduleId: catalog.globalReviewScheduleId,
          );
        }
      });
      await expectClearOfSystemBars(tester);
    });

    testScreen('step sheet', (tester) async {
      await openSheet(
        tester,
        (context) => showStepSheet(
          context,
          reviewSchedule: BuiltInReviewSchedules.standard,
          end: SequenceEnd.standard,
          current: const StepIndexTarget(1),
          offersQueue: true,
          dueAtOf: (target) => sampleNow,
        ),
      );
      await expectClearOfSystemBars(tester);
    });

    testScreen('group picker', (tester) async {
      await openSheet(tester, (context) async {
        final groups = await GroupRepository(database).watchAll().first;
        if (context.mounted) {
          await showGroupPicker(
            context,
            groups: groups,
            selectedGroupId: capitalsId,
          );
        }
      });
      await expectClearOfSystemBars(tester);
    });

    testScreen('contact sheet', (tester) async {
      await openSheet(tester, showContactSheet);
      await expectClearOfSystemBars(tester);
    });
  });
}
