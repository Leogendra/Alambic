// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AlambicDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('v1 to v2 keeps the settings and the groups of an install and changes the defaults '
      'of a new row', () async {
    // The v1 defaults were quiet hours on and a threshold of 5: an existing
    // install keeps them, a row created after the migration gets the new ones.
    const preset = (
      id: 1,
      name: 'Standard',
      intervals: '[]',
      failureBehavior: 'stepBack',
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AlambicDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.presets,
          v1.PresetsData(
            id: preset.id,
            name: preset.name,
            intervals: preset.intervals,
            failureBehavior: preset.failureBehavior,
          ),
        );
        batch.insert(
          oldDb.appSettings,
          const v1.AppSettingsData(
            id: 1,
            globalPresetId: 1,
            scheduleKind: 'fixedTime',
            fixedTime: 12 * 60,
            rangeStart: 9 * 60,
            rangeEnd: 18 * 60,
            notificationMode: 'perCard',
            groupedAction: 'openApp',
            smoothDueDates: 1,
            quietHoursEnabled: 1,
            quietStart: 22 * 60,
            quietEnd: 8 * 60,
            autoGroupEnabled: 1,
            autoGroupThreshold: 5,
          ),
        );
        batch.insert(
          oldDb.cardGroups,
          const v1.CardGroupsData(
            id: 1,
            name: 'Capitals',
            presetId: 1,
            createdAt: 0,
            askedSides: 'front',
            afterLastStep: 'remanence',
            remanenceInterval: 'oneYear',
            typedAnswer: 1,
            backHidden: 0,
          ),
        );
        batch.insert(
          oldDb.distillations,
          const v1.DistillationsData(
            groupId: 1,
            cardsPerBatch: 3,
            prioritizeReviews: 1,
            startedAt: 0,
          ),
        );
        batch.insert(
          oldDb.flashcards,
          const v1.FlashcardsData(
            id: 1,
            groupId: 1,
            frontText: 'Peru',
            backText: 'Lima',
            createdAt: 0,
            state: 'pending',
          ),
        );
      },
      validateItems: (newDb) async {
        final kept = await newDb.select(newDb.appSettings).getSingle();
        expect(kept.smoothDueDates, 1);
        expect(kept.quietHoursEnabled, 1);
        expect(kept.autoGroupThreshold, 5);
        expect(kept.globalPresetId, 1);

        // Rebuilding the groups leaves their distillations and cards alone.
        final group = await newDb.select(newDb.cardGroups).getSingle();
        expect(group.name, 'Capitals');
        expect(group.afterLastStep, 'remanence');
        expect(group.remanenceInterval, 'oneYear');
        expect(group.typedAnswer, 1);
        expect(
          (await newDb.select(newDb.distillations).getSingle()).cardsPerBatch,
          3,
        );
        expect(
          (await newDb.select(newDb.flashcards).getSingle()).frontText,
          'Peru',
        );

        await newDb
            .into(newDb.appSettings)
            .insert(
              v2.AppSettingsCompanion.insert(
                id: const Value(2),
                globalPresetId: 1,
              ),
            );
        final fresh = await (newDb.select(
          newDb.appSettings,
        )..where((row) => row.id.equals(2))).getSingle();
        expect(fresh.quietHoursEnabled, 0);
        expect(fresh.autoGroupThreshold, 10);

        await newDb
            .into(newDb.cardGroups)
            .insert(
              v2.CardGroupsCompanion.insert(
                name: 'Spanish',
                presetId: 1,
                createdAt: 0,
              ),
            );
        final created = await (newDb.select(
          newDb.cardGroups,
        )..where((row) => row.name.equals('Spanish'))).getSingle();
        expect(created.afterLastStep, 'acquired');
        expect(created.remanenceInterval, 'sixMonths');
      },
    );
  });

  test('v2 to v3 drops the grouped reminder action, keeps the groups apart, '
      'leaves the swipe reminder off and keeps the other settings and the '
      'cards', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AlambicDatabase.new,
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.presets,
          const v2.PresetsData(
            id: 1,
            name: 'Standard',
            builtInKey: 'standard',
            intervals: '[]',
            failureBehavior: 'stepBack',
          ),
        );
        batch.insert(
          oldDb.presets,
          const v2.PresetsData(
            id: 2,
            name: 'My schedule',
            intervals: '[1,3,7]',
            failureBehavior: 'restart',
          ),
        );
        batch.insert(
          oldDb.appSettings,
          const v2.AppSettingsData(
            id: 1,
            globalPresetId: 2,
            scheduleKind: 'timeRange',
            fixedTime: 13 * 60,
            rangeStart: 8 * 60,
            rangeEnd: 17 * 60,
            notificationMode: 'grouped',
            groupedAction: 'chainInNotification',
            smoothDueDates: 1,
            quietHoursEnabled: 1,
            quietStart: 23 * 60,
            quietEnd: 7 * 60,
            autoGroupEnabled: 0,
            autoGroupThreshold: 5,
          ),
        );
        batch.insert(
          oldDb.cardGroups,
          const v2.CardGroupsData(
            id: 1,
            name: 'Capitals',
            presetId: 1,
            createdAt: 0,
            askedSides: 'front',
            afterLastStep: 'acquired',
            remanenceInterval: 'sixMonths',
            typedAnswer: 0,
            backHidden: 0,
          ),
        );
        batch.insert(
          oldDb.cardGroups,
          const v2.CardGroupsData(
            id: 2,
            name: 'Spanish',
            presetId: 2,
            createdAt: 0,
            askedSides: 'front',
            afterLastStep: 'acquired',
            remanenceInterval: 'sixMonths',
            typedAnswer: 0,
            backHidden: 0,
          ),
        );
        batch.insert(
          oldDb.flashcards,
          const v2.FlashcardsData(
            id: 1,
            groupId: 1,
            frontText: 'Peru',
            backText: 'Lima',
            createdAt: 0,
            state: 'active',
            step: 2,
            dueAt: 1000,
            notifiedAt: 900,
          ),
        );
      },
      validateItems: (newDb) async {
        expect(
          await newDb.select(newDb.appSettings).getSingle(),
          const v3.AppSettingsData(
            id: 1,
            globalReviewScheduleId: 2,
            notificationTimeKind: 'timeRange',
            fixedTime: 13 * 60,
            rangeStart: 8 * 60,
            rangeEnd: 17 * 60,
            notificationMode: 'grouped',
            mixGroups: 0,
            swipeReminderMinutes: null,
            smoothDueDates: 1,
            quietHoursEnabled: 1,
            quietStart: 23 * 60,
            quietEnd: 7 * 60,
            autoGroupEnabled: 0,
            autoGroupThreshold: 5,
          ),
        );
        // The presets are the review schedules, rows untouched.
        expect(
          await (newDb.select(
            newDb.reviewSchedules,
          )..orderBy([(row) => OrderingTerm.asc(row.id)])).get(),
          const [
            v3.ReviewSchedulesData(
              id: 1,
              name: 'Standard',
              builtInKey: 'standard',
              intervals: '[]',
              failureBehavior: 'stepBack',
            ),
            v3.ReviewSchedulesData(
              id: 2,
              name: 'My schedule',
              builtInKey: null,
              intervals: '[1,3,7]',
              failureBehavior: 'restart',
            ),
          ],
        );
        // Each group keeps its own schedule.
        final groups = await (newDb.select(
          newDb.cardGroups,
        )..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
        expect(groups.map((group) => group.name), ['Capitals', 'Spanish']);
        expect(groups.map((group) => group.reviewScheduleId), [1, 2]);
        expect(
          await newDb.select(newDb.flashcards).getSingle(),
          const v3.FlashcardsData(
            id: 1,
            groupId: 1,
            frontText: 'Peru',
            backText: 'Lima',
            createdAt: 0,
            state: 'active',
            step: 2,
            dueAt: 1000,
            notifiedAt: 900,
            remindAt: null,
          ),
        );
      },
    );
  });
}
