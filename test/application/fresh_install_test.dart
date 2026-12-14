import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/application/whats_new/fresh_install.dart';
import 'package:alambic/data/preferences/interface_settings.dart';

import '../support/fake_interface_settings_store.dart';

void main() {
  late FakeInterfaceSettingsStore store;

  setUp(() => store = FakeInterfaceSettingsStore());

  test('a fresh install records the installed version as seen', () async {
    await recordFreshInstallVersion(store, '1.3.0');
    expect(store.saved.lastSeenVersion, '1.3.0');
  });

  test('a user who updated keeps no version, to see the notes', () async {
    store.saved = const InterfaceSettings(onboardingDone: true);
    await recordFreshInstallVersion(store, '1.3.0');
    expect(store.saved.lastSeenVersion, isNull);
  });

  test('a version already recorded is kept', () async {
    store.saved = const InterfaceSettings(lastSeenVersion: '1.2.0');
    await recordFreshInstallVersion(store, '1.3.0');
    expect(store.saved.lastSeenVersion, '1.2.0');
  });
}
