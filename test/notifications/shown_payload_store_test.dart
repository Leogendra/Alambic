import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:alambic/notifications/android/shown_payload_store.dart';

final _shownAt = DateTime(2026, 12, 8, 9, 30);

void main() {
  late ShownPayloadStore store;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = ShownPayloadStore(SharedPreferencesAsync());
  });

  test('nothing is stored at first', () async {
    expect(await store.load(), isEmpty);
  });

  test(
    'a payload is kept by notification id, and replaced by a new one',
    () async {
      await store.put(4, 'first', shownAt: _shownAt);
      await store.put(-2, 'group', shownAt: _shownAt);
      await store.put(4, 'second', shownAt: _shownAt);

      expect(await store.load(), {4: 'second', -2: 'group'});
    },
  );

  test('a removed id is forgotten', () async {
    await store.put(4, 'first', shownAt: _shownAt);
    await store.put(5, 'other', shownAt: _shownAt);

    await store.remove(4);

    expect(await store.load(), {5: 'other'});
  });

  test('only the ids still on screen are retained', () async {
    await store.put(4, 'first', shownAt: _shownAt);
    await store.put(5, 'other', shownAt: _shownAt);
    await store.put(6, 'closed', shownAt: _shownAt);

    await store.retain({4, 5, 9});

    expect(await store.load(), {4: 'first', 5: 'other'});
  });

  test('the moment a notification was first shown is kept by id', () async {
    await store.put(4, 'prompt', shownAt: _shownAt);
    await store.put(4, 'revealed', shownAt: _shownAt);
    await store.put(5, 'other', shownAt: DateTime(2026, 12, 8, 10));

    expect(await store.shownAt(4), _shownAt);
    expect(await store.shownAt(9), isNull);
  });

  test('payloads stored without their moment are still read', () async {
    await SharedPreferencesAsync().setString(
      'shownNotificationPayloads',
      '{"4":"first","-2":"group"}',
    );

    expect(await store.load(), {4: 'first', -2: 'group'});
    expect(await store.shownAt(4), isNull);

    await store.put(5, 'other', shownAt: _shownAt);

    expect(await store.load(), {4: 'first', -2: 'group', 5: 'other'});
    expect(await store.shownAt(4), isNull);
    expect(await store.shownAt(5), _shownAt);
  });
}
