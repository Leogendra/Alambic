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
    // The grouped reminders lost their choice of action.
    2: (tables) => _withoutColumn(tables, 'app_settings', 'grouped_action'),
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
}
