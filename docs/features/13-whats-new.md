# Feature 13 — What's new

Status: implemented (2026-12-14)

## Goal

After an update, tell the user once what the installed version brings, in a few short points, without getting in the way of their reviews.

## Implementation overview

The notes are written by hand in `assets/whats_new.json`, not taken from `CHANGELOG.md`, whose entries are too long for a phone. The file maps a version to a few points per language:

```json
{ "1.3.0": { "en": ["..."], "fr": ["..."] } }
```

A version with nothing to say has no entry. Three to five points per language, each one sentence. `ReleaseNotesCatalog` (`lib/data/whats_new/`) reads the file once, before the first frame, and `releaseNotesCatalogProvider` hands it to the app. A language without points falls back to English.

### When the sheet shows

`MainShell` asks `pendingReleaseNotesProvider` once its first frame is drawn. `WhatsNewPolicy` (`lib/domain/whats_new/`) decides, from the installed version, the last version seen (`InterfaceSettings.lastSeenVersion`) and the notes of the installed version:

- The version installed is the last one seen: nothing.
- The installed version has no notes: nothing, and the version stays unrecorded until a version with notes is installed.
- Otherwise: the notes of the installed version. Only that version is shown, never the ones skipped by an update over several versions.
- A notification launched the app (`launchedByNotificationProvider`): nothing, and nothing is recorded. The first screen is the review the user came for, and the notes come up at the next launch.
- A fresh install shows nothing. `recordFreshInstallVersion` runs in `main()` before the first frame: when the onboarding is not done and no version is recorded, it records the installed version. A user who updates from a release that recorded nothing has the onboarding done, so it records nothing and they see the notes of their update.

### The sheet

A bottom sheet with a drag handle, taking the height of its notes up to 60% of the screen, scrolling beyond. It reads "What's new in 1.3.0" (`Nouveautés de la version 1.3.0`), then the points as bullets, then a "Got it" button. Closing it in any way, by the button, a swipe down or a touch outside, records the installed version as seen (`InterfaceSettingsController.markWhatsNewSeen`). An app killed while the sheet is open shows it again at the next launch.

### Reopening

When the installed version has notes, "What's new" opens the same sheet from the About panel of Settings, whether or not the notes were seen.

In a debug build, "Replay what's new" in the development tools of Settings records a version older than any release as the last one seen (`InterfaceSettingsController.replayWhatsNew`). The next launch, a hot restart included, then shows the sheet as after an update. It stands in for installing an older build first.

### Releasing

A release with something to say adds its entry to `assets/whats_new.json` in every language of the app. A test fails when the version of `pubspec.yaml` has no entry, or an entry lacks a language or has more than five points.

## Acceptance criteria

- [x] After an update to a version with notes, the first normal launch opens the sheet with the notes of the installed version, in the language of the app.
- [x] Closing the sheet records the version: the next launch shows nothing.
- [x] A fresh install shows nothing, and keeps showing nothing for that version.
- [x] A launch from a notification shows nothing and records nothing.
- [x] A version without notes shows nothing.
- [x] "What's new" in the About panel opens the notes of the installed version at any time, and is absent when that version has none.

## Test strategy

- `WhatsNewPolicy` and `recordFreshInstallVersion` are tested without a widget: seen, unseen, never recorded, no notes, fresh install, replayed onboarding.
- The catalog test reads the real asset: the version of `pubspec.yaml` has notes, every release has one to five points in each language of the app.
- `MainShell` is driven with a fake catalog and the fake version 1.0.0: sheet after an update and version recorded on close, sheet after launch details that come late as on a phone, version already seen, version without notes, launch from a notification, and the About row.
- The sheet has a screen test with captures (light, dark and French), a check on the 60% height and `expectNoOverflow`.
- The launch from a notification detected on Android (`getNotificationAppLaunchDetails`) is checked on a device.

## File mapping

- `assets/whats_new.json` — the notes.
- `lib/domain/whats_new/` — `ReleaseNotes` and `WhatsNewPolicy`.
- `lib/data/whats_new/` — `ReleaseNotesCatalog`, reading the asset.
- `lib/application/whats_new/` — the providers, and `recordFreshInstallVersion`.
- `lib/features/whats_new/whats_new_sheet.dart` — the sheet.
- `lib/app/shell/main_shell.dart` — opens the sheet after the first frame.
- `lib/features/settings/settings_screen.dart` — the "What's new" row of the About panel.
- `lib/data/preferences/` — `lastSeenVersion`, stored with the other interface preferences.
- `lib/notifications/android/android_notifications.dart` — whether a notification launched the app.
