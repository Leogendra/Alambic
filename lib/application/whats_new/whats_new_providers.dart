import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/whats_new/release_notes_catalog.dart';
import '../../domain/whats_new/release_notes.dart';
import '../../domain/whats_new/whats_new_policy.dart';
import '../about/about_providers.dart';
import '../notifications/notification_providers.dart';
import '../preferences/interface_settings_providers.dart';

/// The notes shipped with the app. Overridden by the app entry point; empty
/// by default, so that screens under test show no "What's new".
final releaseNotesCatalogProvider = Provider<ReleaseNotesCatalog>(
  (ref) => const ReleaseNotesCatalog({}),
);

/// The notes of the installed version, whether seen or not, or `null` when
/// that version has none.
final installedReleaseNotesProvider = FutureProvider<ReleaseNotes?>((
  ref,
) async {
  final catalog = ref.watch(releaseNotesCatalogProvider);
  if (catalog.isEmpty) {
    return null;
  } else {
    return catalog.notesOf(await ref.watch(appVersionProvider.future));
  }
});

/// The notes to show now: those of the installed version when the user has
/// not seen them. Nothing when a notification launched the app, so that the
/// first screen is the review the user came for: the notes come up at the
/// next launch.
final pendingReleaseNotesProvider = FutureProvider.autoDispose<ReleaseNotes?>((
  ref,
) async {
  final installedNotes = await ref.watch(installedReleaseNotesProvider.future);
  if (installedNotes == null ||
      await ref.watch(launchedByNotificationProvider)) {
    return null;
  } else {
    return WhatsNewPolicy.notesToShow(
      installedVersion: installedNotes.version,
      lastSeenVersion: ref.read(interfaceSettingsProvider).lastSeenVersion,
      installedNotes: installedNotes,
    );
  }
});
