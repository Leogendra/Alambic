import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/cards/card_state.dart';
import '../../domain/cards/flashcard.dart';
import '../../domain/distillation/distillation.dart';
import '../../domain/notifications/notification_mode.dart';
import '../../domain/notifications/notification_time_kind.dart';
import '../../domain/groups/after_last_step.dart';
import '../../domain/groups/asked_sides.dart';
import '../../domain/groups/card_group.dart';
import '../../domain/groups/remanence_interval.dart';
import '../../domain/review_schedules/built_in_review_schedule_key.dart';
import '../../domain/review_schedules/built_in_review_schedules.dart';
import '../../domain/review_schedules/failure_behavior.dart';
import '../../domain/review_schedules/review_schedule.dart';
import '../../domain/review_schedules/review_schedule_interval.dart';
import '../../domain/reviews/review_outcome.dart';
import '../../domain/reviews/review_record.dart';
import '../../domain/reviews/review_source.dart';
import '../../domain/scheduling/clock_time.dart';
import 'converters/clock_time_converter.dart';
import 'alambic_database.steps.dart';
import 'converters/review_schedule_interval_list_converter.dart';
import 'review_schedule_companions.dart';
import 'tables/app_settings.dart';
import 'tables/card_groups.dart';
import 'tables/distillations.dart';
import 'tables/flashcards.dart';
import 'tables/review_schedules.dart';
import 'tables/review_records.dart';

part 'alambic_database.g.dart';

/// Local SQLite database: the only store of cards, schedules and history.
@DriftDatabase(
  tables: [
    ReviewSchedules,
    AppSettings,
    CardGroups,
    Distillations,
    Flashcards,
    ReviewRecords,
  ],
)
class AlambicDatabase extends _$AlambicDatabase {
  AlambicDatabase(super.executor);

  /// Opens the database file of the app. The connection is shared between
  /// isolates, so that answers given from a notification in the background
  /// refresh the screens of the running app.
  factory AlambicDatabase.open() => AlambicDatabase(
    driftDatabase(
      name: 'alambic',
      native: const DriftNativeOptions(shareAcrossIsolates: true),
    ),
  );

  /// Raised at every schema change, with a migration from the previous
  /// version (`dart run drift_dev make-migrations`). Without one, drift
  /// refuses to open an older file rather than lose its data. The backups
  /// of the previous version need their step in `BackupMigration` too.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: _create,
    onUpgrade: (migrator, from, to) async {
      // Rebuilding `card_groups` would cascade into the distillations of its
      // groups with foreign keys enforced: they are off for the migration,
      // then checked.
      await customStatement('PRAGMA foreign_keys = OFF');
      await transaction(
        () => migrator.runMigrationSteps(
          from: from,
          to: to,
          steps: migrationSteps(
            // Only column defaults change (quiet hours off, auto grouping
            // threshold 10, groups learned after their last step): the
            // tables are rebuilt with their rows as they are, so existing
            // installs keep their values.
            from1To2: (migrator, schema) async {
              await migrator.alterTable(TableMigration(schema.appSettings));
              await migrator.alterTable(TableMigration(schema.cardGroups));
            },
            // The grouped notifications always offer to chain their cards: the
            // column that chose it goes. The groups can be mixed, kept apart
            // by default. A swiped notification may come back the same day,
            // off by default. The other settings stay. The presets become
            // the review schedules: their table and the columns that point
            // to them are renamed, with their rows as they are.
            from2To3: (migrator, schema) async {
              await migrator.renameTable(schema.reviewSchedules, 'presets');
              await migrator.alterTable(
                TableMigration(
                  schema.cardGroups,
                  columnTransformer: {
                    schema.cardGroups.reviewScheduleId:
                        const CustomExpression<int>('preset_id'),
                  },
                ),
              );
              await migrator.alterTable(
                TableMigration(
                  schema.appSettings,
                  columnTransformer: {
                    schema.appSettings.globalReviewScheduleId:
                        const CustomExpression<int>('global_preset_id'),
                    schema.appSettings.notificationTimeKind:
                        const CustomExpression<String>('schedule_kind'),
                  },
                  newColumns: [
                    schema.appSettings.mixGroups,
                    schema.appSettings.swipeReminderMinutes,
                  ],
                ),
              );
              await migrator.addColumn(
                schema.flashcards,
                schema.flashcards.remindAt,
              );
            },
          ),
        ),
      );
      final brokenLinks = await customSelect('PRAGMA foreign_key_check').get();
      assert(brokenLinks.isEmpty, '${brokenLinks.map((row) => row.data)}');
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _create(Migrator migrator) async {
    await migrator.createAll();
    await _seedBuiltInReviewSchedules();
  }

  /// Creates the shipped review schedules and makes Standard the global one.
  Future<void> _seedBuiltInReviewSchedules() async {
    int? standardId;
    for (final reviewSchedule in BuiltInReviewSchedules.all) {
      final id = await into(reviewSchedules)
          .insert(ReviewScheduleCompanions.forInsert(reviewSchedule));
      if (reviewSchedule.builtInKey == BuiltInReviewScheduleKey.standard) {
        standardId = id;
      }
    }
    await into(
      appSettings,
    ).insert(AppSettingsCompanion.insert(globalReviewScheduleId: standardId!));
  }
}
