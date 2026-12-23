import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/app/widgets/choice_tile.dart';
import 'package:alambic/application/groups/group_file_providers.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/group_file/group_file.dart';
import 'package:alambic/data/group_file/group_file_archive.dart';
import 'package:alambic/data/group_file/invalid_group_file_exception.dart';
import 'package:alambic/data/group_file/invalid_group_file_kind.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/features/groups/group_detail_screen.dart';
import 'package:alambic/features/groups/group_settings_screen.dart';
import 'package:alambic/features/groups/groups_screen.dart';
import 'package:alambic/features/groups/import_csv_screen.dart';
import 'package:alambic/features/groups/import_groups_screen.dart';

import '../../support/fake_group_files.dart';
import '../../support/fixed_clock.dart';
import '../../support/sample_data.dart';
import '../../support/screen_harness.dart';
import '../../support/test_database.dart';
import '../../support/test_screen.dart';

void main() {
  late AlambicDatabase database;
  late FakeGroupFiles files;
  late int capitalsId;

  setUp(() {
    database = openTestDatabase();
    files = FakeGroupFiles();
  });

  tearDown(() => closeTestDatabase(database));

  Future<void> seed(WidgetTester tester) => tester.runAsync(() async {
    capitalsId = await seedSampleData(
      SampleServices(database, FixedClock(sampleNow)),
    );
  });

  /// Shows the screen [build] makes from the id of the seeded "Capitals".
  Future<void> pump(
    WidgetTester tester,
    Widget Function(int capitalsId) build,
  ) async {
    await seed(tester);
    await pumpScreen(
      tester,
      build(capitalsId),
      overrides: [
        ...screenOverrides(database, sampleNow),
        groupFilesProvider.overrideWithValue(files),
      ],
    );
  }

  /// Gives the database and the fake dialogs time to answer.
  Future<void> settle(WidgetTester tester, {bool Function()? until}) async {
    for (var wait = 0; wait < 100 && !(until?.call() ?? false); wait++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
      if (until == null && wait == 10) {
        break;
      }
    }
    await tester.pumpAndSettle();
  }

  bool shown(Type type) => find.byType(type).evaluate().isNotEmpty;

  Future<Map<String, int>> groupIds(WidgetTester tester) async {
    final groups = await tester.runAsync(
      () => GroupRepository(database).watchAll().first,
    );
    return {for (final group in groups!) group.name: group.id};
  }

  Future<List<String>> cardFronts(WidgetTester tester, int groupId) async {
    final cards = await tester.runAsync(
      () => CardRepository(database).getCardsOfGroup(groupId),
    );
    return [for (final card in cards!) card.frontText!];
  }

  group('import', () {
    /// The file of a group of two cards, as another phone would have saved it.
    Uint8List fileOf(String name) => const GroupFileArchive().encode(
      GroupFile(
        name: name,
        cards: const [
          GroupFileCard(frontText: 'Paris', backText: 'France'),
          GroupFileCard(frontText: 'Rome', backText: 'Italy'),
        ],
      ),
    );

    Finder inDialog(String text) => find.descendant(
      of: find.byType(SimpleDialog),
      matching: find.text(text),
    );

    /// "New", then "Import groups".
    Future<void> openSources(WidgetTester tester) async {
      await pump(
        tester,
        (_) => const Scaffold(body: SafeArea(child: GroupsScreen())),
      );
      await tester.tap(find.text(l10n.commonNew));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(l10n.newGroupImport));
      await tester.pumpAndSettle();
    }

    /// Picks a file that holds [bytes], from the line [source].
    Future<void> importFile(
      WidgetTester tester,
      Uint8List bytes, {
      String? source,
    }) async {
      files.picked = bytes;
      await openSources(tester);
      await tester.tap(inDialog(source ?? l10n.appTitle));
    }

    testScreen('says what can be imported, and from which apps', (
      tester,
    ) async {
      files.picked = fileOf('Europe');
      await openSources(tester);

      expect(inDialog(l10n.importFromTitle), findsOneWidget);
      expect(find.byType(ChoiceTile), findsNWidgets(3));
      expect(inDialog(l10n.importFromAlambicHint), findsOneWidget);
      expect(inDialog(l10n.importFromAnkiHint), findsOneWidget);
      expect(inDialog(l10n.importFromTextHint), findsOneWidget);
      await captureShot(
        tester,
        find.byType(SimpleDialog),
        'groups_import_from',
      );
      await expectNoOverflow(tester);

      await tester.tapAt(Offset.zero);
      await settle(tester);
      expect(find.byType(SimpleDialog), findsNothing);
      expect(files.pickedFolder, isNull);
    });

    testScreen('creates the group with its cards in order and opens it', (
      tester,
    ) async {
      await importFile(tester, fileOf('Europe'));
      await settle(tester, until: () => shown(GroupDetailScreen));

      expect(find.byType(GroupDetailScreen), findsOneWidget);
      final ids = await groupIds(tester);
      expect(await cardFronts(tester, ids['Europe']!), ['Paris', 'Rome']);
    });

    testScreen('asks for another name when the name is taken, starting from '
        'the first free one', (tester) async {
      await importFile(tester, fileOf('Capitals'));
      await settle(tester, until: () => shown(AlertDialog));

      expect(find.text(l10n.groupImportNameTakenTitle), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Capitals (1)'), findsOneWidget);
      await captureShot(tester, find.byType(AlertDialog), 'groups_import_name');
      await tester.tap(find.text(l10n.commonOk));
      await settle(tester, until: () => shown(GroupDetailScreen));

      final ids = await groupIds(tester);
      expect(await cardFronts(tester, ids['Capitals (1)']!), ['Paris', 'Rome']);
      expect(await cardFronts(tester, ids['Capitals']!), hasLength(4));
    });

    testScreen('creates nothing when the name is not given', (tester) async {
      await importFile(tester, fileOf('Capitals'));
      await settle(tester, until: () => shown(AlertDialog));
      await tester.tap(find.text(l10n.commonCancel));
      await settle(tester);

      expect(await groupIds(tester), hasLength(3));
      expect(find.byType(GroupDetailScreen), findsNothing);
    });

    /// The decks of the Anki fixture: "Anatomy" has no card to import.
    Uint8List ankiPackage() =>
        File('test/support/fixtures/anki/decks.apkg').readAsBytesSync();

    Future<void> openChoice(WidgetTester tester) async {
      await importFile(tester, ankiPackage(), source: l10n.importFromAnki);
      await settle(tester, until: () => shown(ImportGroupsScreen));
    }

    bool? isTicked(WidgetTester tester, String title) => tester
        .widget<Checkbox>(
          find.descendant(
            of: find.ancestor(
              of: find.text(title),
              matching: find.byType(MergeSemantics),
            ),
            matching: find.byType(Checkbox),
          ),
        )
        .value;

    testScreen('lists the groups of a file that has several, all ticked but '
        'the one without any card', (tester) async {
      await openChoice(tester);

      expect(isTicked(tester, 'History'), isTrue);
      expect(isTicked(tester, 'Lang / Spanish'), isTrue);
      expect(isTicked(tester, 'Anatomy'), isFalse);
      expect(isTicked(tester, l10n.groupImportSelectAll), isTrue);
      expect(find.text('5 cards · 1 skipped'), findsOneWidget);
      expect(find.text('no card · 1 skipped'), findsOneWidget);
      expect(find.text(l10n.groupImportButton(3)), findsOneWidget);
      await captureShot(tester, find.byType(Scaffold).last, 'groups_import');
      await expectNoOverflow(tester);

      await tester.tap(find.text('Anatomy'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.groupImportButton(3)), findsOneWidget);
    });

    testScreen('creates the groups left ticked, renamed, and says how many', (
      tester,
    ) async {
      await openChoice(tester);
      await tester.tap(find.text('Lang / Spanish / Verbs'));
      await tester.pumpAndSettle();
      expect(isTicked(tester, l10n.groupImportSelectAll), isNull);

      // "History" is renamed after a group that exists.
      await tester.tap(find.byTooltip(l10n.groupImportRename).first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Capitals',
      );
      await tester.tap(find.text(l10n.commonOk));
      await settle(
        tester,
        until: () => find.text('Capitals (1)').evaluate().isNotEmpty,
      );
      await tester.tap(find.text(l10n.groupImportButton(2)));
      // "drawn" is skipped when the file is read, "lost" when its image is.
      final message = l10n.groupImportDoneSkipped(l10n.groupImportDone(2), 2);
      await settle(
        tester,
        until: () => find.text(message).evaluate().isNotEmpty,
      );

      expect(find.text(message), findsOneWidget);
      expect(find.byType(GroupDetailScreen), findsNothing);
      final ids = await groupIds(tester);
      expect(ids.keys, containsAll(['Capitals (1)', 'Lang / Spanish']));
      expect(ids, hasLength(5));
      expect(await cardFronts(tester, ids['Capitals (1)']!), hasLength(3));
    });

    testScreen('unticks then ticks every group at once', (tester) async {
      await openChoice(tester);

      await tester.tap(find.text(l10n.groupImportSelectAll));
      await tester.pumpAndSettle();
      expect(isTicked(tester, 'History'), isFalse);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, l10n.groupImportButton(0)),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(find.text(l10n.groupImportSelectAll));
      await tester.pumpAndSettle();
      expect(isTicked(tester, 'History'), isTrue);
      expect(isTicked(tester, 'Anatomy'), isFalse);
    });

    testScreen('creates nothing when the choice is left', (tester) async {
      await openChoice(tester);
      await tester.pageBack();
      await settle(tester, until: () => !files.pickedFolder!.existsSync());

      expect(find.byType(ImportGroupsScreen), findsNothing);
      expect(await groupIds(tester), hasLength(3));
      expect(files.pickedFolder!.existsSync(), isFalse);
    });

    /// Picks the file [name] that holds [text], up to its preview.
    Future<void> openCsv(
      WidgetTester tester,
      String text, {
      String name = 'Animals.csv',
    }) async {
      files.pickedName = name;
      await importFile(tester, utf8.encode(text), source: l10n.importFromText);
      await settle(tester, until: () => shown(ImportCsvScreen));
    }

    const spanish =
        'word,example,meaning\n'
        'casa,La casa es grande.,house\n'
        'perro,,dog\n'
        'gato,El gato duerme.,cat';

    /// Opens the choice of [row] and touches [option].
    Future<void> choose(WidgetTester tester, String row, String option) async {
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceTile, option));
      await tester.pumpAndSettle();
    }

    testScreen('shows the first cards of a CSV file, then creates its group '
        'with the columns chosen', (tester) async {
      await openCsv(tester, spanish);
      expect(find.text('Animals'), findsOneWidget);
      expect(find.text(l10n.csvSeparatorComma), findsOneWidget);
      expect(find.text('word'), findsOneWidget);
      expect(find.text(l10n.csvSkippedRows(1)), findsOneWidget);
      expect(find.text(l10n.csvImportButton(2)), findsOneWidget);

      // Without titles, the first line is a card too.
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text(l10n.csvColumn(1)), findsOneWidget);
      expect(find.text(l10n.csvImportButton(3)), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await choose(tester, l10n.cardBack, 'meaning');
      expect(find.text('dog'), findsOneWidget);
      expect(find.text(l10n.csvImportButton(3)), findsOneWidget);
      expect(find.textContaining('skipped'), findsNothing);
      await captureShot(
        tester,
        find.byType(ImportCsvScreen),
        'groups_import_csv',
      );
      await expectNoOverflow(tester);

      await tester.tap(find.text(l10n.groupNameLabel));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Pets');
      await tester.tap(find.text(l10n.commonOk));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.csvImportButton(3)));
      await settle(tester, until: () => shown(GroupDetailScreen));
      expect(find.byType(GroupDetailScreen), findsOneWidget);
      final ids = await groupIds(tester);
      expect(await cardFronts(tester, ids['Pets']!), ['casa', 'perro', 'gato']);
    });

    testScreen('imports a .txt file with a front and a back on each line', (
      tester,
    ) async {
      await openCsv(
        tester,
        'question 1;réponse1\nquestion 2;réponse 2',
        name: 'Questions.txt',
      );
      expect(find.text('Questions'), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      expect(find.text(l10n.csvSeparatorSemicolon), findsOneWidget);
      await tester.tap(find.text(l10n.csvImportButton(2)));
      await settle(tester, until: () => shown(GroupDetailScreen));

      final ids = await groupIds(tester);
      final cards = await tester.runAsync(
        () => CardRepository(database).getCardsOfGroup(ids['Questions']!),
      );
      expect(
        [for (final card in cards!) (card.frontText, card.backText)],
        [('question 1', 'réponse1'), ('question 2', 'réponse 2')],
      );
    });

    testScreen('lists the columns of a CSV file with their first text', (
      tester,
    ) async {
      await openCsv(tester, spanish);
      await tester.tap(find.text(l10n.cardFront));
      await tester.pumpAndSettle();

      expect(find.byType(ChoiceTile), findsNWidgets(3));
      expect(
        find.widgetWithText(ChoiceTile, 'La casa es grande.'),
        findsOneWidget,
      );
      await captureShot(
        tester,
        find.byType(BottomSheet),
        'groups_import_csv_column',
      );
    });

    testScreen('reads a CSV file again with another separator', (tester) async {
      await openCsv(tester, 'a;b,c\nd;e,f', name: 'Animals.txt');
      expect(find.text(l10n.csvSeparatorSemicolon), findsOneWidget);
      expect(find.text('b,c'), findsOneWidget);

      await choose(tester, l10n.bulkSeparator, l10n.csvSeparatorComma);
      expect(find.text('a;b'), findsOneWidget);

      await choose(tester, l10n.bulkSeparator, l10n.csvSeparatorTab);
      expect(find.text(l10n.csvSkippedRows(2)), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, l10n.csvImportButton(0)),
            )
            .onPressed,
        isNull,
      );
    });

    testScreen('a CSV file whose name is taken asks for another one', (
      tester,
    ) async {
      await openCsv(tester, 'city,country\nParis,France', name: 'Capitals.csv');
      await tester.tap(find.text(l10n.csvImportButton(1)));
      await settle(tester, until: () => shown(AlertDialog));

      expect(find.widgetWithText(TextField, 'Capitals (1)'), findsOneWidget);
    });

    testScreen('creates nothing when the preview of a CSV file is left', (
      tester,
    ) async {
      await openCsv(tester, spanish);
      await tester.pageBack();
      await settle(tester);

      expect(find.byType(ImportCsvScreen), findsNothing);
      expect(await groupIds(tester), hasLength(3));
    });

    testScreen('refuses a file that is not a group, with a message', (
      tester,
    ) async {
      await importFile(tester, Uint8List.fromList([1, 2, 3]));
      await settle(
        tester,
        until: () => find.text(l10n.groupFileNotAGroup).evaluate().isNotEmpty,
      );

      expect(find.text(l10n.groupFileNotAGroup), findsOneWidget);
      expect(find.byType(GroupDetailScreen), findsNothing);
      expect(await groupIds(tester), hasLength(3));
    });

    testScreen('refuses a file that is too large, with a message', (
      tester,
    ) async {
      files.pickFailure = const InvalidGroupFileException(
        InvalidGroupFileKind.tooLarge,
        'the zip file is over 52428800 bytes',
      );
      await importFile(tester, Uint8List(0));
      await settle(tester);

      expect(find.text(l10n.groupFileTooLarge), findsOneWidget);
      expect(find.byType(GroupDetailScreen), findsNothing);
      expect(await groupIds(tester), hasLength(3));
    });
  });

  group('export', () {
    Future<void> tapRow(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.tap(find.text(text));
      await settle(tester);
    }

    Future<void> pumpSettings(WidgetTester tester) =>
        pump(tester, (id) => GroupSettingsScreen(groupId: id));

    testScreen('"Save the group" saves a file named after the group', (
      tester,
    ) async {
      await pumpSettings(tester);
      await tapRow(tester, l10n.groupExport);

      expect(files.savedName, 'Capitals.zip');
      final saved = const GroupFileArchive().decode(files.saved!);
      expect(saved.name, 'Capitals');
      expect(saved.cards, hasLength(4));
      expect(find.text(l10n.groupExported), findsOneWidget);
    });

    testScreen('a cancelled save says nothing', (tester) async {
      files.cancelSave = true;
      await pumpSettings(tester);
      await tapRow(tester, l10n.groupExport);

      expect(find.text(l10n.groupExported), findsNothing);
    });

    testScreen('"Share the group" opens the share sheet with the file', (
      tester,
    ) async {
      await pumpSettings(tester);
      await tapRow(tester, l10n.groupExportShare);

      expect(files.sharedName, 'Capitals.zip');
      expect(
        const GroupFileArchive().decode(files.shared!).cards,
        hasLength(4),
      );
    });
  });
}
