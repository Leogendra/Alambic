import 'release_notes.dart';

/// When the "What's new" notes are shown: once per installed version that has
/// some, to a user who updates the app.
abstract final class WhatsNewPolicy {
  /// A first launch: the welcome screens were not gone through and no version
  /// was ever recorded. It has nothing new to learn.
  static bool isFreshInstall({
    required bool onboardingDone,
    required String? lastSeenVersion,
  }) => !onboardingDone && lastSeenVersion == null;

  /// The notes to show for the installed version, or `null` when the version
  /// was already seen or has no notes. Only the installed version is shown,
  /// never the ones skipped by an update over several versions. A version
  /// never recorded is an update from a release that did not record it.
  static ReleaseNotes? notesToShow({
    required String installedVersion,
    required String? lastSeenVersion,
    required ReleaseNotes? installedNotes,
  }) {
    if (lastSeenVersion == installedVersion) {
      return null;
    } else {
      return installedNotes;
    }
  }
}
