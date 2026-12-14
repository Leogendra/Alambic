import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

    Future<void> importFile(WidgetTester tester, Uint8List bytes) async {
      files.picked = bytes;
      await pump(
        tester,
        (_) => const Scaffold(body: SafeArea(child: GroupsScreen())),
      );
      await tester.tap(find.text(l10n.commonNew));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(SimpleDialog),
          matching: find.text(l10n.newGroupImport),
        ),
      );
    }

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

    testScreen('refuses a file that is not a group, with a message', (
      tester,
    ) async {
      await importFile(tester, Uint8List.fromList([1, 2, 3]));
      await settle(tester);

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
      await tapRow(tester, l10n.groupExportSave);

      expect(files.savedName, 'Capitals.zip');
      final saved = const GroupFileArchive().decode(files.saved!);
      expect(saved.name, 'Capitals');
      expect(saved.cards, hasLength(4));
      expect(find.text(l10n.groupExportSaved), findsOneWidget);
    });

    testScreen('a cancelled save says nothing', (tester) async {
      files.cancelSave = true;
      await pumpSettings(tester);
      await tapRow(tester, l10n.groupExportSave);

      expect(find.text(l10n.groupExportSaved), findsNothing);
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
