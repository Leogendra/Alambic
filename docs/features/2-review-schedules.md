# Feature 2 — Review schedules

Status: implemented (2026-11-20)

## Goal

A [review schedule](../lexicon.md#review-schedule) gathers the rhythm of the reviews of a card: interval sequence and failure behaviour. At what time of the day the cards are notified is the [notification time](../lexicon.md#notification-time) of the app, set in Settings; what happens after the last step and whether answers are typed are options of the [group](4-groups.md#sequence-end-and-typed-answer). The user has nothing to set up to begin (Standard applies everywhere), then can pick another review schedule for a group, or create their own. A card has no review schedule of its own: it follows its group.

## Implementation overview

### Shipped review schedules

The database is created with two review schedules:

- **Standard**: 1 d, 2 d, 1 wk, 1 mo, 3 mo, 6 mo. It is the initial global review schedule.
- **Intensive**: 1 h, 3 h, 1 d, 3 d, 1 wk.

Both step back one step when a card is missed.

Each shipped review schedule carries a key (`builtInKey`, a `BuiltInReviewScheduleKey`) that recognises it even after a rename. As long as it keeps the name it was created with, it is shown under its name in the language of the interface ("Intensif" in French, "Intensive" in English); once renamed, it shows the name the user gave it. The editor shows the translated name, and the stored name only changes when the field is edited.

### Cascading resolution

A card follows the review schedule of its group. Every group has exactly one, from its creation: a new group takes the global review schedule of the moment, and keeps its own afterwards, even when another review schedule is made the default. There is no inheritance and no field-by-field override.

Screens and services go through `ReviewScheduleCatalog`, a snapshot of all review schedules and of the review schedule of every group, which resolves the review schedule of many groups without querying the database for each card. The review schedule repository publishes it as a stream and republishes it as soon as a review schedule, the global review schedule or the review schedule of a group changes.

### Review schedule management

A single "Review schedules" row of Settings opens the "Review schedules" screen, one tile per review schedule. Above the tiles, the "Smooth due dates" switch applies to every review schedule ([Feature 1](1-scheduling.md#smoothing-long-intervals)). A tile shows the name, the steps ("1 d · 2 d · 1 wk · 1 mo · 3 mo · 6 mo") and the failure behaviour ("When missed: one step back"). Two buttons act on it: "Edit" opens the editor, "Make default" makes it the global review schedule. The global review schedule shows a "Default" badge in place of that button. "New schedule", at the end of the list, opens the editor on a draft with the Standard values. The tile's menu holds "Duplicate", which stores a copy named "<name> (copy)" right away, and "Delete", except on the global review schedule: another one must be made the default first.

Deleting a review schedule first says how many groups follow it ("2 groups use it: they will move to the default schedule, Standard, keeping their steps and due dates."). Once confirmed, those groups move to the global review schedule and the review schedule is deleted. Making another review schedule the default moves no group: the global review schedule only serves new groups and the groups of a deleted review schedule. Their cards keep their steps and due dates, as for any review schedule change; a step beyond the shorter sequence counts as its last step.

The editor works on a draft and writes nothing before "Save". It sets the name, the sequence and the failure behaviour, nothing else. The sequence is a vertical timeline, the nearest step on top, each step with a remove button as long as another one remains; "Step" under it adds a step as a duration and a unit, from minutes to years. Every addition or removal reorders the sequence from the nearest step to the furthest, so the timeline is always sorted. The failure behaviour, titled "When missed", is a stack of three choice tiles, in this order: "Back to start", "One step back" and "Same step" ([Feature 1](1-scheduling.md#when-missed)). Each tile carries the effect of its behaviour under its name ("A missed card goes back to the previous step."), so that no text has to be squeezed into a segmented control.

A copy is never a shipped review schedule, even when it copies Standard. Shipped review schedules remain editable.

### Review schedule change

Changing the review schedule of a group or the steps of a review schedule rewrites no card: the step and due date of each card stay as they are, a card in remanence stays in remanence, and a learned card stays learned. If the new sequence is shorter, a card beyond it counts as being at the last step: its sheet shows the last step, and its next answer starts from there ([Feature 1](1-scheduling.md#the-step)).

## Acceptance criteria

- [x] A fresh database contains Standard and Intensive, with the intervals above.
- [x] A card follows its group's review schedule; every group has one, a new group taking the global review schedule of the moment.
- [x] A card has no review schedule of its own: neither the card editor nor the card sheet offers one.
- [x] Changing the review schedule of a group or the steps of a review schedule keeps the step and the due date; a step beyond a shorter sequence counts as the last step, and the next answer starts from it; a card in remanence stays in remanence.
- [x] The editor sets the name, the steps and the failure behaviour only.
- [x] The editor lists the steps vertically, and every addition or removal of a step leaves them ordered from the nearest to the furthest.
- [x] A step added in the editor is written in the largest unit that holds it exactly: 24 h become 1 d, 7 d 1 wk, 4 wk or 30 d 1 mo, 12 mo 1 yr. The unit choice starts at hours, a step lasting 1 hour at least.
- [x] A review schedule is created from the Standard values, any review schedule can be edited, a review schedule can be duplicated under a new name.
- [x] A review schedule without a name or without a step cannot be saved.
- [x] The editor lists the failure behaviours as tiles ("Back to start", "One step back", "Same step"), each saying its effect, the chosen one highlighted.
- [x] The global review schedule is chosen with "Make default" on its tile of the "Review schedules" screen, which is reached from a single "Review schedules" row of Settings; it moves no existing group and only serves the groups created afterwards.
- [x] A tile shows the steps and the failure behaviour of its review schedule; its menu duplicates it.
- [x] Any review schedule but the global one can be deleted, after a confirmation that gives the number of groups that follow it; these groups move to the global review schedule, their cards keeping their steps and due dates.

## Test strategy

- The cascade is proven twice: as pure logic on `ReviewScheduleCatalog`, then end to end on an in-memory database, changing the choices through the repositories as the screens do.
- Keeping the step and the due date is checked on the stored data after each kind of change (group, edited steps), not on an in-memory object, then followed by an answer from the last step.
- The order of the sequence is pure logic on `ReviewSchedule.withStep` and `withoutStep` (insertion at the right rank, units mixed, a sequence not sorted at first); the editor test adds then removes a step and reads the order on screen.
- Creation, editing, duplication and rejection of an invalid review schedule are tested through the service, on an in-memory database.
- Deletion is tested through the service on groups and cards read back from the database: the groups that follow the review schedule move to the global one, the others keep theirs, the cards keep their steps and due dates, and the global review schedule is rejected. The screen test checks that the global review schedule offers no "Delete" and that the confirmation counts the groups.
- The "Review schedules" screen and the editor are covered by screen tests with a capture on the shipped review schedules, in light and dark theme; "Make default", "Duplicate" and the smoothing switch are exercised on the screen and checked in the database.

## File mapping

- `lib/domain/review_schedules/` — review schedule model, shipped review schedules, resolution rule and `ReviewScheduleCatalog`.
- `lib/data/repositories/review_schedule_repository.dart` — reading and writing review schedules and the global review schedule, catalog stream (`ReviewScheduleRepository`).
- `lib/data/database/review_schedule_companions.dart` — writing a domain `ReviewSchedule` into its table.
- `lib/application/review_schedules/` — creation, editing, duplication and deletion service (`ReviewScheduleService`); Riverpod providers of the review schedules and the catalog.
- `lib/features/review_schedules/` — list (`review_schedules_screen.dart`), editor (`review_schedule_editor_screen.dart`), step timeline, step dialog and the picker of a group (`review_schedule_picker.dart`), which ends on "New schedule".
- `lib/features/settings/settings_screen.dart` — the "Review schedules" row.

## Technical details

The catalog stream observes three tables (`presets`, settings, groups) through a `SELECT 1` witness query declared on these tables, then rereads everything in a transaction. Drift cannot natively combine several queries into one stream; this keeps each emission a consistent snapshot.

The drift table of the review schedules keeps its original name, `Presets` (SQL table `presets`, columns `preset_id` and `global_preset_id`): renaming it would take a migration for no change visible to the user.
