import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The payload of each notification shown, by notification id. Android lists
/// the notifications on screen without their payload, so the presenter keeps
/// it here to know which card, reminder or digest each one is. The
/// asynchronous API reads the platform store each time, so the app and its
/// background tasks, which run in separate isolates, see each other's writes.
class ShownPayloadStore {
  ShownPayloadStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String _key = 'shownNotificationPayloads';

  final SharedPreferencesAsync _preferences;

  Future<Map<int, String>> load() async {
    final stored = await _preferences.getString(_key);
    if (stored == null) {
      return {};
    }
    final decoded = jsonDecode(stored) as Map<String, dynamic>;
    return decoded.map((id, payload) => MapEntry(int.parse(id), '$payload'));
  }

  Future<void> put(int id, String payload) async =>
      _save({...await load(), id: payload});

  /// Forgets every id but [ids]: the notifications still on screen.
  Future<void> retain(Set<int> ids) async {
    final stored = await load();
    if (stored.keys.any((id) => !ids.contains(id))) {
      await _save({
        for (final MapEntry(:key, :value) in stored.entries)
          if (ids.contains(key)) key: value,
      });
    }
  }

  Future<void> remove(int id) async => _save({...await load()}..remove(id));

  Future<void> _save(Map<int, String> payloads) => _preferences.setString(
    _key,
    jsonEncode(payloads.map((id, payload) => MapEntry('$id', payload))),
  );
}
