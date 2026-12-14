import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The payload of each notification shown, by notification id, with the
/// moment it was first shown. Android lists the notifications on screen
/// without their payload, so the presenter keeps it here to know which card,
/// reminder or digest each one is. The moment lets an update in place keep
/// the notification at its place in the shade. The asynchronous API reads
/// the platform store each time, so the app and its background tasks, which
/// run in separate isolates, see each other's writes.
class ShownPayloadStore {
  ShownPayloadStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _key = 'shownNotificationPayloads';

  final SharedPreferencesAsync _preferences;

  Future<Map<int, String>> load() async => {
    for (final MapEntry(:key, :value) in (await _load()).entries)
      key: value.payload,
  };

  /// When the notification [id] was first shown; `null` when unknown.
  Future<DateTime?> shownAt(int id) async => (await _load())[id]?.shownAt;

  Future<void> put(int id, String payload, {required DateTime shownAt}) async =>
      _save({...await _load(), id: (payload: payload, shownAt: shownAt)});

  /// Replaces the payload of [id], keeping the moment it was first shown;
  /// does nothing for an id not recorded.
  Future<void> replace(int id, String payload) async {
    final stored = await _load();
    final shown = stored[id];
    if (shown != null) {
      await _save({...stored, id: (payload: payload, shownAt: shown.shownAt)});
    }
  }

  /// Forgets every id but [ids]: the notifications still on screen.
  Future<void> retain(Set<int> ids) async {
    final stored = await _load();
    if (stored.keys.any((id) => !ids.contains(id))) {
      await _save({
        for (final MapEntry(:key, :value) in stored.entries)
          if (ids.contains(key)) key: value,
      });
    }
  }

  Future<void> remove(int id) async => _save({...await _load()}..remove(id));

  /// Entries written before the moment was kept are a bare payload.
  Future<Map<int, _Shown>> _load() async {
    final stored = await _preferences.getString(_key);
    if (stored == null) {
      return {};
    }
    final decoded = jsonDecode(stored) as Map<String, dynamic>;
    return decoded.map(
      (id, entry) => MapEntry(int.parse(id), switch (entry) {
        {'payload': final String payload, 'shownAt': final int? shownAt} => (
          payload: payload,
          shownAt: shownAt == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(shownAt),
        ),
        _ => (payload: '$entry', shownAt: null),
      }),
    );
  }

  Future<void> _save(Map<int, _Shown> entries) => _preferences.setString(
    _key,
    jsonEncode({
      for (final MapEntry(:key, :value) in entries.entries)
        '$key': {
          'payload': value.payload,
          'shownAt': value.shownAt?.millisecondsSinceEpoch,
        },
    }),
  );
}

typedef _Shown = ({String payload, DateTime? shownAt});
