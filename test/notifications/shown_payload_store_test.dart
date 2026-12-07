import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:alambic/notifications/android/shown_payload_store.dart';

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
      await store.put(4, 'first');
      await store.put(-2, 'group');
      await store.put(4, 'second');

      expect(await store.load(), {4: 'second', -2: 'group'});
    },
  );

  test('a removed id is forgotten', () async {
    await store.put(4, 'first');
    await store.put(5, 'other');

    await store.remove(4);

    expect(await store.load(), {5: 'other'});
  });

  test('only the ids still on screen are retained', () async {
    await store.put(4, 'first');
    await store.put(5, 'other');
    await store.put(6, 'closed');

    await store.retain({4, 5, 9});

    expect(await store.load(), {4: 'first', 5: 'other'});
  });
}
