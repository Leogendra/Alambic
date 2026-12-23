# Architecture — Alambic

## Role

Alambic is an Android spaced-repetition app where the notification is the main interface. Each card lives in a [group](lexicon.md#group) and has a single progression; a [review schedule](lexicon.md#review-schedule) decides when it comes back. A new card waits in the [queue](lexicon.md#queue) of its group until the group's [distillation](lexicon.md#distillation) introduces it, a few cards at a time. `docs/features/` describes the product as it is built.

It is not a classic flashcard app, and three principles follow from that:

- No status is shown on a card and there is no "N to review" pile to empty: a card shows its next date, and most reviews happen from the notification. Reviewing the due cards from Home, or a whole group at once, stays possible, without a count to bring down.
- Everything can be adjusted, but the defaults work without setting anything up.
- The interface speaks English and French.

## Major pieces

The code is split into layers, from the most stable to the most platform-dependent. A layer only imports the layers listed above it.

- `lib/domain/` holds the business rules in pure Dart: the 4am calendar, the sequence engine, due-date computation, review schedule resolution (`ReviewScheduleCatalog`), the distillation queue and rhythm, the draw of the [asked side](lexicon.md#asked-side), bulk-add parsing, the conversion of the cards of other apps. It imports no Flutter, drift or plugin code, so these rules are tested without a database or an emulator. See [Feature 1](features/1-scheduling.md) and [Feature 2](features/2-review-schedules.md).
- `lib/data/` is persistence. The drift database (`lib/data/database/`) stores domain objects as they are; the repositories (`lib/data/repositories/`) expose reads, writes and streams per concept (cards, groups, review schedules, reviews). They store decisions, they never take any. The card images are files in a folder of the app (`lib/data/images/`), which cards name without their path. See [Feature 0](features/0-foundation.md#database). The backup (`lib/data/backup/`) copies the tables and the images to a zip file and back, see [Feature 9](features/9-backup.md). The group files (`lib/data/group_file/`) are the zip file of one group, to give it to someone else, see [Feature 12](features/12-group-files.md). The import (`lib/data/group_import/`) reads that file, the packages of Anki and the CSV files behind one interface, see [Feature 14](features/14-import-other-apps.md). The "What's new" notes of each release (`lib/data/whats_new/`) are read from an asset, and the sheet that shows them once after an update is described in [Feature 13](features/13-whats-new.md).
- `lib/application/` holds the services that apply domain rules to the data (create a card, answer, duplicate a review schedule) and the Riverpod providers that expose them. The clock (`clockProvider`) is injected here.
- `lib/notifications/` is the platform side of the notifications: the Android implementation of the alarm and notification interfaces owned by `lib/application/notifications/`, the texts of a notification, and the entry points of the background isolates. It is the only place that imports the alarm and notification plugins, so iOS can be added as a second implementation. See [Feature 7](features/7-notifications.md).
- `lib/features/` holds the screens, one folder per screen or family of screens (onboarding, home, groups, cards, session, review_schedules, settings). They read state through providers and act only through services.
- `lib/app/` is the app shell (`AlambicApp`, tabs, "+" button), the theme, the shared widgets that reproduce the mockup components, the margins that keep content clear of the system bars, and text formatting (intervals, review schedules). See [Feature 0](features/0-foundation.md).
- `lib/l10n/` holds the interface texts, as ARB files.

## How the pieces fit

The entry point initialises the notification plugins, opens the database and injects it into Riverpod (`databaseProvider`), together with the Android notification implementations. Repositories publish drift streams; screens observe them through `StreamProvider`s and refresh by themselves after every write, including writes made in another isolate. A user action calls a service, which reads the data it needs, asks the domain for a decision and writes it through the repositories. A service that moves a due date then tells the `ScheduleChangeListener`, implemented by the notification planner, which plans the next wake-ups of the app.

Some decisions depend on the day rather than on a user action: the [distillations](features/8-distillation.md) introduce their cards day after day. Their daily pass runs at app launch and at every wake-up, once per scheduling day.

Notifications run without the app: an alarm or a pressed notification button starts a background isolate, which opens the same database and builds the same services through a `ProviderContainer`, then releases them.

## Design decisions

### The domain does not know the time

Domain functions receive the current moment as a parameter instead of reading the clock. This is what makes the 4am day boundary, sub-day intervals and the distillation rhythm testable without waiting or faking time. Randomness is injected the same way (`randomProvider`): the shuffle of a bulk add and the draw of the asked side are tested with a fixed generator.

### A sequence step is clamped to the current sequence

A card keeps its [step](lexicon.md#step) when its review schedule changes or when the sequence gets shorter. Rather than rewriting the affected cards at change time, the engine clamps the step to the last existing step at each computation. A review schedule change therefore needs no data migration.

### Android first, iOS kept possible

V1 targets Android only. Flutter was chosen so that iOS can follow without a rewrite, and the alarm and notification plugins are only imported behind the interfaces of [Feature 7](features/7-notifications.md#layers), so iOS would be a second implementation of them. Two iOS limits are already known: at most 64 notifications can be pending, which calls for a sliding planning window instead of the 48 wake-ups planned ahead; and chaining cards inside a notification needs a native extension written in Swift.

### The asked side is drawn at display time, never stored

The [asked sides](lexicon.md#asked-sides) of a group change what a display asks, not what is tracked: a card has one progression whichever face was asked. The face is drawn when a session opens or a notification is shown (`AskedSideDraw`), and travels with the notification so that the revealed and the typed answer read the right face. Nothing about it is stored, so changing the option rewrites nothing.
