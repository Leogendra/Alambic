import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/cards/card_draft.dart';
import 'package:alambic/application/cards/draft_image.dart';
import 'package:alambic/application/groups/group_file_service.dart';
import 'package:alambic/data/group_file/group_file.dart';
import 'package:alambic/data/group_file/group_file_archive.dart';
import 'package:alambic/data/repositories/card_repository.dart';

import '../support/fake_group_files.dart';
import '../support/import_device.dart';
import '../support/sample_data.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeGroupFiles drive;
  late ImportDevice device;

  setUp(() {
    drive = FakeGroupFiles();
    device = ImportDevice(drive);
  });

  tearDown(() => device.database.close());

  /// "Capitals", with a fifth card whose front is an image alone.
  Future<int> fillDevice() async {
    final capitals = await seedSampleData(device.services);
    await device.services.cards.create(
      CardDraft(
        frontText: '',
        backText: 'Peru',
        frontImage: const PickedImage('test/support/fixtures/flag.png'),
        groupId: capitals,
      ),
    );
    return capitals;
  }

  Future<GroupFile> save(int groupId) async {
    await device.groupFiles.save(groupId);
    return const GroupFileArchive().decode(drive.saved!);
  }

  test('the file is named after the group, without forbidden characters', () {
    expect(GroupFileService.fileName('Capitals'), 'Capitals.zip');
    expect(GroupFileService.fileName('A/B: "C"?'), 'A B C.zip');
    expect(GroupFileService.fileName('  '), 'group.zip');
  });

  test('the file lists the introduced cards then the queue', () async {
    final capitals = await seedSampleData(device.services);
    await device.services.card('Kenya', 'Nairobi', groupId: capitals);
    await device.services.card('Chile', 'Santiago', groupId: capitals);

    final file = await save(capitals);

    expect(file.cards.map((card) => card.frontText), [
      'Mongolia',
      'Peru',
      'Laos',
      'Myanmar',
      'Kenya',
      'Chile',
    ]);
  });

  test('a card whose image file is gone is exported with its text', () async {
    final capitals = await fillDevice();
    final card = (await CardRepository(
      device.database,
    ).getCardsOfGroup(capitals)).last;
    await device.images.delete(card.frontImagePath!);

    final file = await save(capitals);

    expect(file.cards.length, 4);
    expect(file.images, isEmpty);
  });

  test('sharing hands over the same file as saving', () async {
    final capitals = await fillDevice();

    await device.groupFiles.share(capitals);
    await device.groupFiles.save(capitals);

    expect(drive.sharedName, 'Capitals.zip');
    expect(drive.shared, drive.saved);
  });
}
