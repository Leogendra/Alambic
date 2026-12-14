import 'backup_contents.dart';

typedef _Tables = Map<String, List<Map<String, Object?>>>;

/// Brings the rows of a backup written with an older database schema to a
/// later one, as the database migrations bring an older install: a backup
/// of a previous version of the app can be imported.
///
/// Each schema change needs its step here, next to its database migration.
/// A step works on the rows as stored by SQLite: a column added with a
/// default needs nothing, since an insert without it takes the default.
class BackupMigration {
  const BackupMigration();

  /// Steps by the schema version they start from.
  static final Map<int, _Tables Function(_Tables)> _steps = {
    // Only column defaults changed: the rows are the same.
    1: (tables) => tables,
    // The grouped reminders lost their choice of action; presets became
    // review schedules, and the schedule kind the notification time kind.
    2: (tables) {
      tables = _withoutColumn(tables, 'app_settings', 'grouped_action');
      tables = _renamedTable(tables, 'presets', 'review_schedules');
      tables = _renamedColumn(
        tables,
        'card_groups',
        'preset_id',
        'review_schedule_id',
      );
      tables = _renamedColumn(
        tables,
        'app_settings',
        'global_preset_id',
        'global_review_schedule_id',
      );
      return _renamedColumn(
        tables,
        'app_settings',
        'schedule_kind',
        'notification_time_kind',
      );
    },
  };

  /// [contents] brought to schema [to]. A backup of a later schema, or of a
  /// schema no step starts from, is returned as it is, for the checks of the
  /// import to refuse it.
  BackupContents upgrade(BackupContents contents, {required int to}) {
    var version = contents.schemaVersion;
    var tables = contents.tables;
    while (version < to) {
      final step = _steps[version];
      if (step == null) {
        return contents;
      }
      tables = step(tables);
      version++;
    }
    return BackupContents(
      schemaVersion: version,
      tables: tables,
      images: contents.images,
    );
  }

  static _Tables _withoutColumn(_Tables tables, String table, String column) =>
      {
        for (final MapEntry(key: name, value: rows) in tables.entries)
          name: name == table
              ? [
                  for (final row in rows) {...row}..remove(column),
                ]
              : rows,
      };

  static _Tables _renamedTable(_Tables tables, String from, String to) => {
    for (final MapEntry(key: name, value: rows) in tables.entries)
      name == from ? to : name: rows,
  };

  static _Tables _renamedColumn(
    _Tables tables,
    String table,
    String from,
    String to,
  ) => {
    for (final MapEntry(key: name, value: rows) in tables.entries)
      name: name == table
          ? [
              for (final row in rows)
                {
                  for (final MapEntry(key: column, value: value) in row.entries)
                    column == from ? to : column: value,
                },
            ]
          : rows,
  };
}
