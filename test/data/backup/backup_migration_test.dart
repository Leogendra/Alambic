import 'package:alambic/data/backup/backup_contents.dart';
import 'package:alambic/data/backup/backup_migration.dart';
import 'package:alambic/data/backup/database_snapshot.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../drift/alambic/generated/schema.dart';
import '../../support/test_database.dart';

/// Rows of an install at [version], every column set to a value other than
/// its default, so that a change of default cannot hide a lost value. Schema 2
/// and before name the schedules table "presets" and three columns after it.
Map<String, List<Map<String, Object?>>> rowsAt(int version) => {
  (version < 3 ? 'presets' : 'review_schedules'): [
    {
      'id': 1,
      'name': 'Standard',
      'built_in_key': 'standard',
      'intervals': '[]',
      'failure_behavior': 'stepBack',
    },
  ],
  'app_settings': [
    {
      'id': 1,
      (version < 3 ? 'global_preset_id' : 'global_review_schedule_id'): 1,
      (version < 3 ? 'schedule_kind' : 'notification_time_kind'): 'timeRange',
      'fixed_time': 13 * 60,
      'range_start': 8 * 60,
      'range_end': 17 * 60,
      'notification_mode': 'grouped',
      if (version < 3) 'grouped_action': 'openApp',
      if (version >= 3) 'mix_groups': 1,
      'smooth_due_dates': 1,
      'quiet_hours_enabled': 1,
      'quiet_start': 23 * 60,
      'quiet_end': 7 * 60,
      'auto_group_enabled': 0,
      'auto_group_threshold': 5,
      'paused_at': 1000,
      'pause_shifted_day': 2000,
    },
  ],
  'card_groups': [
    {
      'id': 1,
      'name': 'Capitals',
      (version < 3 ? 'preset_id' : 'review_schedule_id'): 1,
      'created_at': 0,
      'asked_sides': 'random',
      'after_last_step': 'remanence',
      'remanence_interval': 'oneYear',
      'typed_answer': 1,
      'back_hidden': 1,
    },
  ],
  'distillations': [
    {
      'group_id': 1,
      'cards_per_batch': 3,
      'prioritize_reviews': 1,
      'paused_at': 3000,
      'started_at': 0,
      'last_batch_day': 4000,
      'last_advanced_day': 5000,
    },
  ],
  'flashcards': [
    {
      'id': 1,
      'group_id': 1,
      'front_text': 'Peru',
      'front_image_path': 'flag.png',
      'back_text': 'Lima',
      'back_image_path': null,
      'created_at': 0,
      'state': 'active',
      'step': 2,
      'due_at': 6000,
      'last_reviewed_at': 7000,
      'notified_at': 8000,
      'queue_position': null,
    },
  ],
  'review_records': [
    {
      'id': 1,
      'card_id': 1,
      'reviewed_at': 7000,
      'outcome': 'correct',
      'is_bonus': 0,
      'step_before': 1,
      'step_after': 2,
      'state_after': 'active',
      'due_at_after': 6000,
      'source': 'notification',
    },
  ],
};

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final verifier = SchemaVerifier(GeneratedHelper());
  final current = GeneratedHelper.versions.last;

  for (final version in GeneratedHelper.versions.where((v) => v < current)) {
    test('a backup of schema $version brought to schema $current imports '
        'the rows of an install migrated from it', () async {
      final schema = await verifier.schemaAt(version);
      final old = rowsAt(version);
      for (final table in DatabaseSnapshot.insertionOrder) {
        final oldTable = table == 'review_schedules' ? 'presets' : table;
        for (final row in old[oldTable]!) {
          schema.rawDatabase.execute(
            'INSERT INTO "$oldTable" (${row.keys.map((name) => '"$name"').join(', ')}) '
            'VALUES (${List.filled(row.length, '?').join(', ')})',
            row.values.toList(),
          );
        }
      }
      final database = AlambicDatabase(schema.newConnection());

      final migrated = await DatabaseSnapshot(database).read();
      final upgraded = const BackupMigration().upgrade(
        BackupContents(schemaVersion: version, tables: old, images: const {}),
        to: current,
      );
      // Through an import: a column added since takes its default there.
      final imported = openTestDatabase();
      await DatabaseSnapshot(imported).replaceAll(upgraded.tables);

      expect(upgraded.schemaVersion, current);
      expect(await DatabaseSnapshot(imported).read(), migrated);
      await database.close();
      await imported.close();
    });
  }

  test('a backup of schema 2 gets the renamed table and columns, '
      'with the same values', () {
    final old = rowsAt(2);
    final expected = rowsAt(3);

    final upgraded = const BackupMigration().upgrade(
      BackupContents(schemaVersion: 2, tables: old, images: const {}),
      to: 3,
    );

    expect(upgraded.tables['review_schedules'], expected['review_schedules']);
    expect(upgraded.tables['card_groups'], expected['card_groups']);
    final settings = upgraded.tables['app_settings']!.single;
    expect(settings['global_review_schedule_id'], 1);
    expect(settings['notification_time_kind'], 'timeRange');
    expect(settings['fixed_time'], 13 * 60);
    expect(upgraded.tables.containsKey('presets'), isFalse);
    final columns = {
      for (final rows in upgraded.tables.values)
        for (final row in rows) ...row.keys,
    };
    for (final oldName in ['preset_id', 'global_preset_id', 'schedule_kind']) {
      expect(columns, isNot(contains(oldName)));
    }
  });

  test('a backup of a later schema is left as it is', () {
    final contents = BackupContents(
      schemaVersion: current + 1,
      tables: rowsAt(current),
      images: const {},
    );

    final upgraded = const BackupMigration().upgrade(contents, to: current);

    expect(upgraded.schemaVersion, current + 1);
    expect(upgraded.tables, contents.tables);
  });
}
