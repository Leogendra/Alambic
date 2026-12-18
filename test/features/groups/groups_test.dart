import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/application/randomness.dart';
import 'package:alambic/domain/distillation/distillation_queue.dart';
import 'package:alambic/domain/distillation/distillation_settings.dart';
import 'package:alambic/domain/groups/asked_sides.dart';
import 'package:alambic/domain/reviews/review_outcome.dart';
import 'package:alambic/domain/reviews/review_source.dart';
import 'package:alambic/domain/scheduling/card_schedule.dart';
import 'package:alambic/features/cards/add_cards_button.dart';
import 'package:alambic/features/cards/bulk_add_screen.dart';
import 'package:alambic/features/cards/card_editor_screen.dart';
import 'package:alambic/features/cards/card_list_tile.dart';
import 'package:alambic/features/cards/card_sheet_screen.dart';
import 'package:alambic/features/distillation/distill_screen.dart';
import 'package:alambic/features/groups/group_detail_screen.dart';
import 'package:alambic/features/groups/group_settings_screen.dart';
import 'package:alambic/features/groups/groups_screen.dart';
import 'package:alambic/features/groups/ready_groups_screen.dart';
import 'package:alambic/features/session/session_screen.dart';

import '../../support/fixed_clock.dart';
import '../../support/screen_harness.dart';
import '../../support/sample_data.dart';
import '../../support/test_database.dart';
import '../../support/test_screen.dart';

void main() {
  late AlambicDatabase database;
  late SampleServices samples;
  late int capitalsId;

  setUp(() async {
    database = openTestDatabase();
  });

  tearDown(() => closeTestDatabase(database));

  Future<void> seed(WidgetTester tester) async {
    await tester.runAsync(() async {
      samples = SampleServices(database, FixedClock(sampleNow));
      capitalsId = await seedSampleData(samples);
    });
  }

  /// Adds to Capitals a card acquired at the end of its sequence.
  Future<void> seedAcquired(WidgetTester tester) => tester.runAsync(() async {
    final cardId = await samples.card('Chile', 'Santiago', groupId: capitalsId);
    await CardRepository(database).applySchedule(cardId, CardSchedule.acquired);
  });

  /// Adds to Capitals a queue of two cards, Kenya then Morocco.
  Future<void> seedWaiting(WidgetTester tester) => tester.runAsync(() async {
    await samples.card('Kenya', 'Nairobi', groupId: capitalsId);
    await samples.card('Morocco', 'Rabat', groupId: capitalsId);
  });

  /// Makes Capitals distill; its first batch comes out at once, so it goes
  /// before the cards that must wait.
  Future<void> activate(WidgetTester tester) => tester.runAsync(
    () => samples.distillations.activate(
      capitalsId,
      const DistillationSettings(),
    ),
  );

  testScreen('groups tab, "distillation" on a distilled group', (tester) async {
    await seed(tester);
    await activate(tester);
    await pumpScreen(
      tester,
      const Scaffold(body: SafeArea(child: GroupsScreen())),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.text('4 cards · distillation'), findsOneWidget);
    expect(find.text('2 cards'), findsOneWidget);
    await captureShot(tester, find.byType(GroupsScreen), 'groups_tab');
    await expectNoOverflow(tester);
  });

  testScreen('groups tab with a paused distillation', (tester) async {
    await seed(tester);
    await tester.runAsync(() async {
      await samples.distillations.activate(
        capitalsId,
        const DistillationSettings(),
      );
      await samples.distillations.pause(capitalsId);
    });
    await pumpScreen(
      tester,
      const Scaffold(body: SafeArea(child: GroupsScreen())),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.text('4 cards · Paused'), findsOneWidget);
    await captureShot(tester, find.byType(GroupsScreen), 'groups_tab_paused');
    await expectNoOverflow(tester);
  });

  testScreen('groups tab searching a card', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      const Scaffold(body: SafeArea(child: GroupsScreen())),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.enterText(find.byType(TextField), 'an');
    await tester.pumpAndSettle();
    for (final country in ['Mongolia', 'Laos', 'Myanmar']) {
      expect(find.text(country), findsOneWidget);
    }
    expect(find.text('Peru'), findsNothing);
    await captureShot(tester, find.byType(GroupsScreen), 'groups_search');
    await expectNoOverflow(tester);
  });

  testScreen('groups tab keeps the results on screen while typing', (
    tester,
  ) async {
    await seed(tester);
    await pumpScreen(
      tester,
      const Scaffold(body: SafeArea(child: GroupsScreen())),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pumpAndSettle();
    expect(find.text('Mongolia'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'an');
    await tester.pump();
    expect(find.text('No card found'), findsNothing);
    expect(find.text('Mongolia'), findsOneWidget);
  });

  testScreen('groups tab clearing the search', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      const Scaffold(body: SafeArea(child: GroupsScreen())),
      overrides: screenOverrides(database, sampleNow),
    );
    final clearButton = find.byTooltip('Clear');
    expect(clearButton, findsNothing);

    await tester.enterText(find.byType(TextField), 'an');
    await tester.pumpAndSettle();
    expect(clearButton, findsOneWidget);
    expect(find.text('Mongolia'), findsOneWidget);

    await tester.tap(clearButton);
    await tester.pumpAndSettle();
    expect(clearButton, findsNothing);
    expect(find.text('Mongolia'), findsNothing);
    expect(find.text('New'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    await expectNoOverflow(tester);
  });

  group('"New"', () {
    Future<void> openNew(WidgetTester tester) async {
      await seed(tester);
      await pumpScreen(
        tester,
        const Scaffold(body: SafeArea(child: GroupsScreen())),
        overrides: screenOverrides(database, sampleNow),
      );
      await tester.tap(find.text(l10n.commonNew));
      await tester.pumpAndSettle();
    }

    Finder inDialog(String text) => find.descendant(
      of: find.byType(SimpleDialog),
      matching: find.text(text),
    );

    Finder inSheet(String text) => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text(text, findRichText: true),
    );

    /// The ready-to-use group cards are read from the assets.
    Future<void> waitForReadyGroupCards(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }

    Finder onReadyGroups(String text) => find.descendant(
      of: find.byType(ReadyGroupsScreen),
      matching: find.text(text),
    );

    /// Opens "Ready-to-use groups", from "New".
    Future<void> openReadyGroups(WidgetTester tester) async {
      await openNew(tester);
      await tester.tap(inDialog(l10n.newGroupReady));
      await tester.pumpAndSettle();
    }

    /// Picks the language of the cards from the title bar of "Ready-to-use groups".
    Future<void> pickLanguage(WidgetTester tester, String language) async {
      await tester.tap(onReadyGroups('English'));
      await tester.pumpAndSettle();
      await tester.tap(inSheet(language));
      await tester.pumpAndSettle();
    }

    /// Opens the sheet of the capitals, from "Ready-to-use groups".
    Future<void> openCapitals(WidgetTester tester) async {
      await tester.tap(onReadyGroups('Capitals'));
      await tester.pumpAndSettle();
      await waitForReadyGroupCards(tester);
    }

    /// Touches [text] in the sheet.
    Future<void> tapInSheet(WidgetTester tester, String text) async {
      await tester.ensureVisible(inSheet(text));
      await tester.tap(inSheet(text));
      await tester.pumpAndSettle();
    }

    /// Touches "Create the group" and waits for the group page it opens.
    Future<void> createFromSheet(WidgetTester tester) async {
      await tapInSheet(tester, l10n.readyGroupSheetCreate);
      for (
        var wait = 0;
        wait < 100 && find.byType(GroupDetailScreen).evaluate().isEmpty;
        wait++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    Future<Map<String, int>> groupIds(WidgetTester tester) async {
      final groups = await tester.runAsync(
        () => GroupRepository(database).watchAll().first,
      );
      return {for (final group in groups!) group.name: group.id};
    }

    testScreen('offers an empty group, a ready-to-use group or a file', (
      tester,
    ) async {
      await openNew(tester);
      expect(inDialog(l10n.newGroupEmpty), findsOneWidget);
      expect(inDialog(l10n.newGroupReady), findsOneWidget);
      expect(inDialog(l10n.newGroupReadyHint), findsOneWidget);
      expect(inDialog(l10n.newGroupImport), findsOneWidget);
      expect(inDialog(l10n.newGroupImportHint), findsOneWidget);
      expect(inDialog('Capitals'), findsNothing);
      await captureShot(tester, find.byType(SimpleDialog), 'groups_new');
      await expectNoOverflow(tester);
    });

    testScreen(
      '"Ready-to-use groups" lists the themes, its cards in the language of '
      'the app',
      (tester) async {
        await openReadyGroups(tester);
        expect(onReadyGroups(l10n.readyGroupsTitle), findsOneWidget);
        expect(onReadyGroups('English'), findsOneWidget);
        expect(onReadyGroups('Capitals'), findsOneWidget);
        expect(onReadyGroups('GEOGRAPHY'), findsOneWidget);
        expect(onReadyGroups('World or by continent'), findsNWidgets(2));
        await captureShot(
          tester,
          find.byType(ReadyGroupsScreen),
          'groups_ready_groups',
        );
        await expectNoOverflow(tester);
      },
    );

    testScreen('the language of the cards is picked from the title bar, the '
        'app\'s first', (tester) async {
      await openReadyGroups(tester);
      await tester.tap(onReadyGroups('English'));
      await tester.pumpAndSettle();
      expect(inSheet(l10n.readyGroupsLanguage), findsOneWidget);
      expect(
        tester.getTopLeft(inSheet('English')).dy,
        lessThan(tester.getTopLeft(inSheet('Français')).dy),
      );
      expect(inSheet('11 groups'), findsOneWidget);
      expect(inSheet('15 groups'), findsOneWidget);
      await captureShot(
        tester,
        find.byType(BottomSheet),
        'groups_ready_groups_language',
      );
      await tester.tap(inSheet('Français'));
      await tester.pumpAndSettle();
      expect(onReadyGroups('Français'), findsOneWidget);
      expect(onReadyGroups('English'), findsNothing);
    });

    testScreen('"Empty group" asks for its name, then creates it', (
      tester,
    ) async {
      await openNew(tester);
      await tester.tap(inDialog(l10n.newGroupEmpty));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'History');
      await tester.tap(find.text(l10n.commonOk));
      await tester.pumpAndSettle();
      expect((await groupIds(tester)).keys, contains('History'));
    });

    testScreen('a theme opens on the whole world, in the language of the '
        'app', (tester) async {
      await openReadyGroups(tester);
      await openCapitals(tester);
      expect(inSheet('Capitals · World'), findsOneWidget);
      expect(inSheet('196 cards'), findsOneWidget);
      expect(inSheet('Afghanistan  →  Kabul'), findsOneWidget);
      for (final region in [
        'World',
        'Africa',
        'America',
        'Asia',
        'Europe',
        'Oceania',
      ]) {
        expect(inSheet(region), findsOneWidget);
      }
      expect(inSheet('Français'), findsNothing);
      await captureShot(
        tester,
        find.byType(BottomSheet),
        'groups_new_ready_group',
      );
      await expectNoOverflow(tester);
    });

    testScreen('the preview of a theme with images shows a thumbnail in place '
        'of an icon', (tester) async {
      await openReadyGroups(tester);
      await tester.tap(onReadyGroups('Flags'));
      await tester.pumpAndSettle();
      await waitForReadyGroupCards(tester);
      expect(inSheet('Flags · World'), findsOneWidget);
      expect(inSheet('196 cards'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Image),
        ),
        findsNWidgets(3),
      );
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byIcon(Icons.image_outlined),
        ),
        findsNothing,
      );
      await captureShot(tester, find.byType(BottomSheet), 'groups_new_flags');
      await expectNoOverflow(tester);
    });

    testScreen('the sheet keeps its height while the cards of a new choice '
        'are read', (tester) async {
      await openReadyGroups(tester);
      await openCapitals(tester);
      final sheetHeight = tester.getSize(find.byType(BottomSheet)).height;
      // One frame: the cards of Europe are not read yet.
      await tester.ensureVisible(inSheet('Europe'));
      await tester.tap(inSheet('Europe'));
      await tester.pump();
      expect(tester.getSize(find.byType(BottomSheet)).height, sheetHeight);
      await waitForReadyGroupCards(tester);
      expect(inSheet('46 cards'), findsOneWidget);
      expect(inSheet('Albania  →  Tirana'), findsOneWidget);
    });

    testScreen('a region in another language than the app is created in its '
        'language, then opened in place of "Ready-to-use groups"', (
      tester,
    ) async {
      await openReadyGroups(tester);
      await pickLanguage(tester, 'Français');
      await openCapitals(tester);
      await tapInSheet(tester, 'Europe');
      await waitForReadyGroupCards(tester);
      expect(inSheet('Capitales · Europe'), findsOneWidget);
      expect(inSheet('46 cards'), findsOneWidget);
      expect(inSheet('Albanie  →  Tirana'), findsOneWidget);
      await captureShot(
        tester,
        find.byType(BottomSheet),
        'groups_new_ready_group_region',
      );
      await createFromSheet(tester);

      final groupId = (await groupIds(tester))['Capitales · Europe'];
      expect(groupId, isNotNull);
      final cards = await tester.runAsync(
        () => CardRepository(database).getCardsOfGroup(groupId!),
      );
      expect(cards, hasLength(46));
      expect(cards!.every((card) => card.isPending), isTrue);
      expect(cards.map((card) => card.backText), contains('Bruxelles'));
      expect(
        tester
            .widget<GroupDetailScreen>(find.byType(GroupDetailScreen))
            .groupId,
        groupId,
      );
      expect(find.byType(ReadyGroupsScreen), findsNothing);
    });

    testScreen('a ready-to-use group already named so is opened, not created '
        'again', (tester) async {
      await openReadyGroups(tester);
      await openCapitals(tester);
      final existingId = await tester.runAsync(
        () => samples.groups.create('Capitals · World'),
      );
      await createFromSheet(tester);

      expect(
        (await groupIds(tester)).keys
            .where((name) => name == 'Capitals · World'),
        hasLength(1),
      );
      final cards = await tester.runAsync(
        () => CardRepository(database).getCardsOfGroup(existingId!),
      );
      expect(cards, isEmpty);
      expect(
        tester
            .widget<GroupDetailScreen>(find.byType(GroupDetailScreen))
            .groupId,
        existingId,
      );
    });
  });

  for (final (brightness, suffix) in [
    (Brightness.light, ''),
    (Brightness.dark, '_dark'),
  ]) {
    testScreen('group detail, ${brightness.name} theme', (tester) async {
      await seed(tester);
      await activate(tester);
      await seedAcquired(tester);
      await seedWaiting(tester);
      await pumpScreen(
        tester,
        GroupDetailScreen(groupId: capitalsId),
        brightness: brightness,
        overrides: screenOverrides(database, sampleNow),
      );
      expect(find.text('Capitals'), findsOneWidget);
      expect(find.text('In progress · 4'), findsOneWidget);
      await captureShot(
        tester,
        find.byType(GroupDetailScreen),
        'group_detail$suffix',
      );
      await expectNoOverflow(tester);
    });
  }

  testScreen('without distillation, the waiting cards say nothing of where '
      'they stand', (tester) async {
    await seed(tester);
    await seedWaiting(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.text('Waiting · 2'), findsOneWidget);
    expect(find.text('waiting'), findsNothing);
    expect(find.text('next'), findsNothing);
  });

  testScreen('"Review all" sits beside the first section title', (
    tester,
  ) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    final title = tester.getRect(find.textContaining('In progress'));
    final button = tester.getRect(
      find.ancestor(
        of: find.text('Review all'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(title.bottom, closeTo(button.bottom, 1));
    expect(find.text('Cards'), findsNothing);
  });

  testScreen('the "+" button opens two separate floating buttons above it, '
      'and a close button in its place', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.byIcon(Icons.playlist_add), findsNothing);
    final plus = tester.getRect(find.byTooltip(l10n.addCardsTooltip));
    await tester.tap(find.byTooltip(l10n.addCardsTooltip));
    await tester.pumpAndSettle();
    await captureShot(tester, find.byType(Overlay).first, 'add_cards_buttons');
    final card = tester.getRect(find.text(l10n.addCardsOne));
    final bulk = tester.getRect(find.text(l10n.addCardsBulk));
    expect(bulk.bottom, lessThan(card.top));
    expect(card.bottom, lessThan(plus.top));
    expect(tester.getRect(find.byTooltip(l10n.commonClose)), plus);
    await tester.tap(find.byTooltip(l10n.commonClose));
    await tester.pumpAndSettle();
    expect(find.text(l10n.addCardsOne), findsNothing);
  });

  testScreen('touching beside the floating buttons closes them', (
    tester,
  ) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.tap(find.byTooltip(l10n.addCardsTooltip));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 100));
    await tester.pumpAndSettle();
    expect(find.text(l10n.addCardsOne), findsNothing);
    expect(find.byType(CardEditorScreen), findsNothing);
  });

  testScreen('"Add a card" opens the card editor on the group', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.tap(find.byTooltip(l10n.addCardsTooltip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.addCardsOne));
    await tester.pumpAndSettle();
    final editor = tester.widget<CardEditorScreen>(
      find.byType(CardEditorScreen),
    );
    expect(editor.initialGroupId, capitalsId);
  });

  testScreen('"Add several cards" opens the bulk add on the group', (
    tester,
  ) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.tap(find.byTooltip(l10n.addCardsTooltip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.addCardsBulk));
    await tester.pumpAndSettle();
    final bulk = tester.widget<BulkAddScreen>(find.byType(BulkAddScreen));
    expect(bulk.initialGroupId, capitalsId);
  });

  testScreen('three sections with their counts; the head of the queue is '
      '"next"', (tester) async {
    await seed(tester);
    await activate(tester);
    await seedAcquired(tester);
    await seedWaiting(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    final acquired = find.text('Learned · 1');
    await tester.scrollUntilVisible(acquired, 200);
    expect(find.text('In progress · 4'), findsOneWidget);
    expect(find.text('Waiting · 2'), findsOneWidget);
    expect(find.text('next'), findsOneWidget);
    expect(find.text('waiting'), findsNothing);
    final kenya = find.ancestor(
      of: find.text('Kenya'),
      matching: find.byType(CardListTile),
    );
    expect(
      find.descendant(of: kenya, matching: find.text('next')),
      findsOneWidget,
    );
    expect(find.text('Active'), findsNothing);
    expect(find.textContaining('Review the'), findsNothing);
  });

  testScreen('the acquired cards are apart, folded until touched', (
    tester,
  ) async {
    await seed(tester);
    await seedAcquired(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    final title = find.text('Learned · 1');
    await tester.scrollUntilVisible(title, 200);
    expect(find.text('Chile'), findsNothing);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.text('Chile'), findsOneWidget);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.text('Chile'), findsNothing);
  });

  for (final (brightness, suffix) in [
    (Brightness.light, ''),
    (Brightness.dark, '_dark'),
  ]) {
    testScreen('group settings, ${brightness.name} theme', (tester) async {
      await seed(tester);
      await pumpScreen(
        tester,
        GroupSettingsScreen(groupId: capitalsId),
        brightness: brightness,
        overrides: screenOverrides(database, sampleNow),
      );
      expect(find.text(l10n.cardReviewSchedule), findsNothing);
      expect(find.text(l10n.groupAfterLastStep), findsNothing);
      await captureShot(
        tester,
        find.byType(GroupSettingsScreen),
        'group_settings$suffix',
      );
      await expectNoOverflow(tester);
    });
  }

  testScreen('the group settings set the typed answer', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupSettingsScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.runAsync(() async {
      await tester.tap(find.byType(Switch).first);
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    final group = await tester.runAsync(
      () => GroupRepository(database).find(capitalsId),
    );
    expect(group!.typedAnswer, isTrue);
  });

  testScreen('the group settings set the asked side', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupSettingsScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.groupAskedBack));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    final group = await tester.runAsync(
      () => GroupRepository(database).find(capitalsId),
    );
    expect(group!.askedSides, AskedSides.back);
  });

  testScreen('"Hide the back" hides the backs of the list and "Show" brings '
      'them back', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.text('Lima'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.groupBackHide));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    final group = await tester.runAsync(
      () => GroupRepository(database).find(capitalsId),
    );
    expect(group!.backHidden, isTrue);
    expect(group.askedSides, AskedSides.front);
    expect(find.text('Peru'), findsOneWidget);
    expect(find.text('Lima'), findsNothing);
    expect(find.text('Show the back'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.groupBackShow));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.text('Lima'), findsOneWidget);
  });

  for (final (askedSides, leads) in [
    (AskedSides.front, 'Peru'),
    (AskedSides.back, 'Lima'),
    (AskedSides.random, 'Peru'),
  ]) {
    testScreen(
      'the group page leads with the ${leads == 'Peru' ? 'front' : 'back'} '
      'when the asked side is ${askedSides.name}',
      (tester) async {
        await seed(tester);
        await tester.runAsync(
          () => samples.groups.setAskedSides(capitalsId, askedSides),
        );
        await pumpScreen(
          tester,
          GroupDetailScreen(groupId: capitalsId),
          overrides: screenOverrides(database, sampleNow),
        );
        final other = leads == 'Peru' ? 'Lima' : 'Peru';
        expect(
          tester.getTopLeft(find.text(leads)).dy,
          lessThan(tester.getTopLeft(find.text(other)).dy),
        );
      },
    );
  }

  testScreen('"Hide the back" keeps the asked face alone when the back is '
      'asked', (tester) async {
    await seed(tester);
    await tester.runAsync(() async {
      await samples.groups.setAskedSides(capitalsId, AskedSides.back);
      await samples.groups.setBackHidden(capitalsId, hidden: true);
    });
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    expect(find.text('Lima'), findsOneWidget);
    expect(find.text('Peru'), findsNothing);
  });

  testScreen('"Distill" opens the activation of the distillation', (
    tester,
  ) async {
    await seed(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.tap(find.widgetWithText(FilledButton, l10n.distillTitle));
    await tester.pumpAndSettle();
    expect(find.byType(DistillScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Start distilling'), 200);
    expect(find.text('Start distilling'), findsOneWidget);
  });

  testScreen('"Review all" asks the due cards, then the others, then the '
      'queue, without the acquired ones', (tester) async {
    await seed(tester);
    final ids = (await tester.runAsync(() async {
      final cards = await CardRepository(database).getCardsOfGroup(capitalsId);
      await samples.reviews.answer(
        cards.first.id,
        ReviewOutcome.correct,
        source: ReviewSource.session,
      );
      final chile = await samples.card(
        'Chile',
        'Santiago',
        groupId: capitalsId,
      );
      return [for (final card in cards) card.id, chile];
    }))!;
    await seedAcquired(tester);
    await pumpScreen(
      tester,
      GroupDetailScreen(groupId: capitalsId),
      overrides: screenOverrides(database, sampleNow),
    );
    await tester.ensureVisible(find.text(l10n.groupReviewAll));
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.groupReviewAll));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    final session = tester.widget<SessionScreen>(find.byType(SessionScreen));
    expect(session.isBonus, isFalse);
    expect(session.raisesMissedPending, isTrue);
    expect(session.items.map((item) => item.cardId), [
      ids[1],
      ids[2],
      ids[3],
      ids[0],
      ids[4],
    ]);
  });

  group('the queue', () {
    /// Capitals, distilling, then a queue of Kenya, Morocco, Nepal and Oman.
    Future<List<String>> seedQueue(WidgetTester tester) async {
      await seed(tester);
      await activate(tester);
      const queue = ['Kenya', 'Morocco', 'Nepal', 'Oman'];
      await tester.runAsync(() async {
        for (final country in queue) {
          await samples.card(country, 'capital', groupId: capitalsId);
        }
      });
      return queue;
    }

    Future<void> pumpGroup(WidgetTester tester, {Brightness? brightness}) =>
        pumpScreen(
          tester,
          GroupDetailScreen(groupId: capitalsId),
          brightness: brightness ?? Brightness.light,
          overrides: [
            ...screenOverrides(database, sampleNow),
            randomProvider.overrideWithValue(Random(7)),
          ],
        );

    /// The fronts of the queue of Capitals, in the order stored.
    Future<List<String?>> storedQueue(WidgetTester tester) async =>
        (await tester.runAsync(() async {
          final cards = await CardRepository(database)
              .getCardsOfGroup(capitalsId);
          return [
            for (final card in DistillationQueue.inOrder(cards)) card.frontText,
          ];
        }))!;

    /// Lets the database write what was asked, then settles.
    Future<void> settleWrites(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }

    Finder rowOf(String front) =>
        find.ancestor(of: find.text(front), matching: find.byType(Row)).first;

    Future<void> tapIn(
      WidgetTester tester,
      String front,
      String tooltip,
    ) async {
      await tester.tap(
        find.descendant(of: rowOf(front), matching: find.byTooltip(tooltip)),
      );
      await tester.pump();
      await settleWrites(tester);
    }

    Future<void> reorder(WidgetTester tester) async {
      await tester.ensureVisible(find.byTooltip(l10n.groupReorder));
      await tester.tap(find.byTooltip(l10n.groupReorder));
      await tester.pumpAndSettle();
    }

    testScreen('a long press drags a card to another place, and "next" '
        'follows', (tester) async {
      await seedQueue(tester);
      await pumpGroup(tester);
      final nepal = find.text('Nepal');
      await tester.ensureVisible(nepal);
      await tester.pumpAndSettle();
      final distance =
          tester.getCenter(nepal).dy - tester.getCenter(find.text('Kenya')).dy;
      final gesture = await tester.startGesture(tester.getCenter(nepal));
      await tester.pump(const Duration(seconds: 1));
      for (var step = 0; step < 10; step++) {
        await gesture.moveBy(Offset(0, -(distance + 20) / 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      await settleWrites(tester);
      expect(await storedQueue(tester), ['Nepal', 'Kenya', 'Morocco', 'Oman']);
      expect(
        find.descendant(
          of: find.ancestor(of: nepal, matching: find.byType(CardListTile)),
          matching: find.text('next'),
        ),
        findsOneWidget,
      );
      expect(find.text('next'), findsOneWidget);
    });

    testScreen('a tap still opens the card sheet', (tester) async {
      await seedQueue(tester);
      await pumpGroup(tester);
      await tester.ensureVisible(find.text('Morocco'));
      await tester.tap(find.text('Morocco'));
      await tester.pumpAndSettle();
      expect(find.byType(CardSheetScreen), findsOneWidget);
    });

    for (final (brightness, suffix) in [
      (Brightness.light, ''),
      (Brightness.dark, '_dark'),
    ]) {
      testScreen('"Reorder" shows compact rows that move to the head or the '
          'end, ${brightness.name} theme', (tester) async {
        await seedQueue(tester);
        await pumpGroup(tester, brightness: brightness);
        await reorder(tester);
        expect(find.text(l10n.groupReorderDone), findsOneWidget);
        expect(find.byTooltip(l10n.groupReorder), findsNothing);
        expect(find.byIcon(Icons.drag_handle), findsNWidgets(4));
        // The "+" button is gone, so it cannot cover the last rows.
        expect(find.byType(AddCardsButton), findsNothing);
        await tester.ensureVisible(find.text('Oman'));
        await tester.pumpAndSettle();
        await captureShot(
          tester,
          find.byType(GroupDetailScreen),
          'group_reorder$suffix',
        );
        await expectNoOverflow(tester);
        await tapIn(tester, 'Kenya', l10n.cardSheetToEnd);
        expect(await storedQueue(tester), [
          'Morocco',
          'Nepal',
          'Oman',
          'Kenya',
        ]);
        await tapIn(tester, 'Oman', l10n.cardSheetToHead);
        expect(await storedQueue(tester), [
          'Oman',
          'Morocco',
          'Nepal',
          'Kenya',
        ]);
        // In reordering, a tap does not open the card.
        await tester.tap(find.text('Nepal'));
        await tester.pumpAndSettle();
        expect(find.byType(CardSheetScreen), findsNothing);
        await tester.tap(find.text(l10n.groupReorderDone));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.drag_handle), findsNothing);
        expect(find.byType(AddCardsButton), findsOneWidget);
        expect(find.text('next'), findsOneWidget);
        expect(
          find.descendant(
            of: find.ancestor(
              of: find.text('Oman'),
              matching: find.byType(CardListTile),
            ),
            matching: find.text('next'),
          ),
          findsOneWidget,
        );
      });
    }

    testScreen('"Shuffle the queue" draws a new order once confirmed', (
      tester,
    ) async {
      final queue = await seedQueue(tester);
      await pumpGroup(tester);
      await reorder(tester);
      await tester.tap(find.byTooltip(l10n.groupShuffleQueue));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.commonCancel));
      await tester.pumpAndSettle();
      expect(await storedQueue(tester), queue);
      await tester.tap(find.byTooltip(l10n.groupShuffleQueue));
      await tester.pumpAndSettle();
      expect(find.text(l10n.groupShuffleConfirmTitle), findsOneWidget);
      await tester.tap(find.text(l10n.groupShuffleConfirm));
      await tester.pump();
      await settleWrites(tester);
      final shuffled = [...queue]..shuffle(Random(7));
      expect(shuffled, isNot(queue));
      expect(await storedQueue(tester), shuffled);
    });

    testScreen('a group without card in progress has "Review all" and '
        '"Reorder" side by side on the queue title', (tester) async {
      late int riversId;
      await tester.runAsync(() async {
        samples = SampleServices(database, FixedClock(sampleNow));
        riversId = await samples.groups.create('Rivers');
        for (final river in ['Nile', 'Amazon']) {
          await samples.card(river, 'river', groupId: riversId);
        }
      });
      await pumpScreen(
        tester,
        GroupDetailScreen(groupId: riversId),
        overrides: screenOverrides(database, sampleNow),
      );
      final title = tester.getRect(find.text('Waiting · 2'));
      final reviewAll = tester.getRect(
        find.ancestor(
          of: find.text(l10n.groupReviewAll),
          matching: find.byType(OutlinedButton),
        ),
      );
      final reorderButton = tester.getRect(find.byTooltip(l10n.groupReorder));
      expect(title.right, lessThanOrEqualTo(reviewAll.left));
      expect(reviewAll.right, lessThanOrEqualTo(reorderButton.left));
      await expectNoOverflow(tester);
    });

    testScreen('a queue of one card offers no reordering', (tester) async {
      await tester.runAsync(() async {
        samples = SampleServices(database, FixedClock(sampleNow));
        final riversId = await samples.groups.create('Rivers');
        await samples.card('Nile', 'river', groupId: riversId);
        capitalsId = riversId;
      });
      await pumpGroup(tester);
      expect(find.text('Waiting · 1'), findsOneWidget);
      expect(find.byTooltip(l10n.groupReorder), findsNothing);
    });
  });
}
