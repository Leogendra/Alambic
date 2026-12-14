import '../../data/preferences/interface_settings_store.dart';
import '../../domain/whats_new/whats_new_policy.dart';

/// Records [installedVersion] as seen on a fresh install, which has nothing
/// new to learn. Run before the first frame, once the version is known: a
/// user who updates already has the onboarding done or a version recorded,
/// and keeps the notes of the version they update to.
Future<void> recordFreshInstallVersion(
  InterfaceSettingsStore store,
  String installedVersion,
) async {
  final settings = await store.load();
  final isFreshInstall = WhatsNewPolicy.isFreshInstall(
    onboardingDone: settings.onboardingDone,
    lastSeenVersion: settings.lastSeenVersion,
  );
  if (isFreshInstall) {
    await store.save(settings.copyWith(lastSeenVersion: installedVersion));
  }
}
