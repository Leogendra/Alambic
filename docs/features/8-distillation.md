# Feature 8 — Distillation

Status: implemented (2026-12-13)

## Goal

Introduce the cards of a group a few at a time ("one piece of knowledge a day") instead of making them all due at once. The [distillation](../lexicon.md#distillation) of a group takes its [pending](../lexicon.md#pending) cards and hands them to review at the rhythm "N cards a day"; each card then follows its review schedule like any other. It is the only way a card enters review.

## Implementation overview

### Activating

A distillation is a permanent setting of a group, at most one per group. The group does not distill until the user activates it from its page: until then its cards stay pending. Activating introduces the first batch the same day, or at the end of the global pause when it is on. A group with an empty queue can be activated too: the cards added later arrive at its pace.

When the daily slot has already passed, the first batch is due at once and activating notifies it at once, instead of at the next wake-up, which Android rounds to the minute. Where notifications are allowed, a drop leaves the "Start distilling" button and rises to the status bar, over the group page, as if the app sent the notification from there. The drop carries no text: the notification itself says what arrived, and a copy of it in the app would double it. It is the user's cue that a distillation sends its cards this way. Nothing flies when no notification went out: the slot is still to come, the queue is empty, the notification time or the quiet hours hold the notification back, or notifications are refused. The drop does not play when the system asks for no animation.

### Queue

The [queue](../lexicon.md#queue) of a group is its pending cards in a fixed order, and the distillation takes its cards from the head of it. That order is the only one: the distillation has no order setting. The user changes it by hand: a card goes to the head or the end of the queue from its sheet ([Feature 3](3-cards.md#card-sheet)); on the group page, a card is dragged to any place, sent to the head or the end, or the whole queue is shuffled ([Feature 4](4-groups.md#reordering-the-queue)). Each move writes the ranks of the whole queue again, from 0, so that the order stored is the order shown.

A card created in the group, moved into it while pending, or put back in the queue from its sheet joins the end of the queue, and a pending card missed in "Review all" goes to its head ([Feature 4](4-groups.md#review-all)); a bulk add joins it as a whole batch, in the order chosen on its screen ([Feature 3](3-cards.md#bulk-add)). A card moved out of the group leaves it, keeping its progression if it was introduced.

### Rhythm

The distillation makes one pass per scheduling day, by the first pass that sees it: at app launch, or at any wake-up of the app. A running distillation plans a wake-up at the start (4am) of the day it owes its next batch, so cards are introduced with the app closed. When that wake-up is missed, the phone being off at 4am, it fires at restart, and the pass runs then; opening the app runs it too. Introducing a card makes it due today at the [daily slot](../lexicon.md#daily-slot), due right away when the slot has passed. It then follows its review schedule.

A batch of N cards arrives every day; the first one arrives on activation. A batch arrives only when a card is ready to leave the queue (pending): while the queue is empty, nothing arrives, and the first pass after a card joins brings it in. A batch short of cards gives what the queue holds.

At most one batch arrives per pass, and missed batches are never caught up: after a week with the phone off, a single batch arrives, then one a day again. The reviews due meanwhile stay due.

### Adjusting

The settings stay editable: "Cards per day" and "Prioritize reviews". Each change is saved at once, without "Save": a few taps on the stepper save each value in turn. The next batch arrives at the earliest today, with the new settings. When today's pass already ran, the new settings apply from the next pass.

### Prioritizing reviews

With "Prioritize reviews" (off by default, so that "N cards a day" is what arrives), a day brings max(0, N − the cards of the group due at the pass) new cards. Every card due at that moment counts: due today, late, introduced and not answered yet. A review of less than a day that falls later the same day does not count. The cards that do not arrive stay at the head of the queue, and the next batch comes the next day, with the same computation.

Reviews always arrive on their due date: the distillation never moves them. With 3 cards a day, day 1 brings three new cards; one is missed (due the next day) and two are answered (due in three days), so day 2 brings the missed card and two new ones. With 1 card a day, a card planned a week ago and a card missed yesterday both fall today: both arrive, without a new card.

Without the option, the N new cards of a day arrive whatever is due.

### Pause

A distillation is paused and resumed from its "Distill" screen, opened from its group page; the button applies at once, without "Save". A paused distillation introduces nothing. Its introduced cards follow their review schedule and keep being notified: no due date moves, during the pause or at its end. There is no stop and no end.

The global pause is started from the Notifications category of Settings after a confirmation, and ended from Home's banner or from Settings. It is meant for time away from the app: coming back after a month brings back the cards as they stood when the pause started, not a month of late reviews. While it lasts:

- every distillation is held back the same way as by its own pause;
- no notification is shown ([Feature 7](7-notifications.md#pauses));
- every card with a [due date](../lexicon.md#due-date) has it moved forward one day for each day of pause, at the same clock time. A card late by two days when the pause started is still late by two days when it ends.

The cards stay reviewable from the app: a card answered during the pause gets its due date from the answer, and then moves forward with the others. A pause started and ended on the same scheduling day moves nothing. The global pause leaves each distillation's own pause alone: a distillation paused before it is still paused after it.

Resuming, from either pause, processes the current day if it was not processed yet: a single batch arrives if one is owed, as after days with the phone off. A distillation resumed on a day already processed waits for the next one.

### Screens

While the group does not distill, its page shows a large "Distill" button ([Feature 4](4-groups.md#group-page)). Once activated, a tile takes its place, with no title above it: a "Distillation" tag, or "Paused since Nov 3" with a pause icon, a settings button that opens the "Distill" screen, then, aligned left, the rhythm ("1 card a day", "3 cards a day").

The "Distill" screen starts with a line that reads the [notification time](../lexicon.md#notification-time) of the app ("Cards arrive every day at the notification time (12:00)."), then the "Rhythm" settings: "Cards per day" (1 by default) and "Prioritize reviews" (off by default, explaining that each card due takes the place of a new card). A "Review schedule" section follows them: the review schedule the group follows, with its steps as chips (1 d, 2 d, 1 wk…) and its failure behaviour ("When missed: one step back"). The name opens the review schedule picker of the group ("Choose a schedule"), which ends on "New schedule": the editor on a new review schedule, which the group follows once saved. "Edit" opens the review schedule editor ([Feature 2](2-review-schedules.md)). An "After the last step" section follows: a segmented control "Remanence" / "Learned", with remanence a second one for its interval (3 months, 6 months, 1 year), and a line saying what the choice does: the interval the cards will actually come back at, which is the last step of the review schedule when it is longer than the one chosen, or that a learned card never comes back ([Feature 4](4-groups.md#sequence-end-and-typed-answer)). This is the only place where the review schedule and the end of sequence of a group are set: both change the estimate below. They apply at once, without "Save", and switching the end of sequence applies at once to the cards past their last step ([Feature 1](1-scheduling.md#after-the-last-step)); a review schedule edited here changes for every group that follows it. An estimate of the last arrival follows, with the settings being chosen ("44 cards · last one arrives around December 23", see [Estimates](#estimates)), or a line saying no card waits. It ends on "Start distilling", which first asks for notifications when they are not allowed, and activates whatever the answer: refused, the cards stay reviewable in the app, and Settings offers to allow them ([Feature 7](7-notifications.md)). Opened from the group page, it is titled "Adjust the distillation", starts from the current settings, saves each change at once and has no button at the end. There, a "Pause" or "Resume" button follows the settings, with a line saying that no new card arrives while the reviews go on ("Paused since November 3: no new card arrives, reviews go on." while paused); a paused distillation shows "13 cards waiting · paused" instead of its estimate, and so does any distillation during the global pause.

On Home, the new cards of a group have one line per day ([Feature 6](6-home.md#new-cards)), and count in the totals of the coming month and year.

### Estimates

The "Distill" screen and Home announce the arrivals to come from the rhythm, day after day from the next batch day until the queue is empty: today until today's pass ran, otherwise the day after the last batch, never before tomorrow. A paused distillation, or any during the global pause, announces nothing.

Without "Prioritize reviews", every day brings N cards: the last one arrives `ceil(waiting / N)` days after the first batch.

With it, each day gives up a place for every review of the group falling that day, and the estimate plays the reviews out as if every card were always answered "Correct", on its due day:

- A card already introduced follows the sequence of its group's review schedule from its next due date, then stops when the group acquires its cards (the default), or goes on at its remanence interval over and over. On today, the cards due right now count, late ones included; a card due later today does not.
- A card not introduced yet follows the same sequence from its arrival day: it is answered that day, and its first review falls one interval later. Its reviews take places on the days after, so each new card pushes the last arrival back.
- An interval of less than a day brings the next review back the same day: it is not counted again.

Failures are not played, nor lateness: an announced arrival can slip, which is why the screens say "around". The estimate looks two years ahead.

The sheet of a pending card gives its own arrival from the same forecast: the day by which as many cards came out as its rank in the queue. A paused distillation, the global pause or a group that does not distill give no date, and say so. A queue that does not fit, because the reviews take every place or the rhythm is too slow, is announced as "more than 2 years"; Home keeps its own limit of a year.

## Acceptance criteria

- [x] A group does not distill until activated; activating introduces the first batch the same day.
- [x] The distillation takes the head of the queue; it has no order setting. A card moved by hand, from its sheet or from the group page, dragged, sent to the head or the end, or a shuffled queue, arrives in that order.
- [x] A batch of N cards arrives every day, one at most per pass, the day starting at 4am, with the app closed; missed batches are not caught up.
- [x] A card added to the group joins the end of the queue, even when the queue was empty; a card moved out of the group leaves it.
- [x] One distillation per group; it is adjusted, paused and resumed, never stopped.
- [x] Adjusting changes the number of cards per day and "Prioritize reviews", each saved at once, without "Save"; the new settings apply from today's pass, or the next one when it already ran.
- [x] Prioritizing reviews: a day brings N new cards minus the cards of the group due at the pass, late and unanswered ones included; reviews are never moved.
- [x] "Start distilling" asks for notifications when they are not allowed, and activates even when they are refused.
- [x] Activating after the daily slot notifies the first batch at once and sends a drop from the button to the top of the screen; with the slot still to come, the queue empty or notifications refused, there is neither notification nor drop.
- [x] The "Distill" screen activates or adjusts, with an estimate of the last arrival: N cards a day, or, with "Prioritize reviews", the days left free by the reviews of the group, those of the cards to come played as always answered "Correct", within two years.
- [x] The "Distill" screen shows the review schedule of the group with its steps, and edits it, swaps it or creates another at once.
- [x] The "Distill" screen sets what comes after the last step at once, remanence with its interval or learned, and says what the choice does.
- [x] The group page follows the distillation (pause, waiting cards, rhythm) with a single settings button.
- [x] A paused distillation, and every distillation during the global pause, introduces nothing. Resuming brings a single batch at most; the global pause leaves each distillation's own pause alone.
- [x] The pause of a distillation moves no due date. The global pause moves every due date forward one day per day of pause, including the cards answered during it.
- [x] A missed 4am wake-up runs the pass at restart, or at the opening of the app.
- [x] The sheet of a pending card estimates its own arrival with the same rules, or says why it has none.

## Test strategy

- The rhythm (`DistillationRhythm`) is tested as pure functions: batch owed the day after the last one, new cards with and without "Prioritize reviews", next introduction day, and the forecast of arrivals: batches until the queue is empty, places taken by the reviews of the group (late ones today, not a review of less than a day already answered) and by those of the cards to come, a day fully taken, a forecast bounded to two years, saturated by the reviews.
- The review load (`ReviewLoad`) is tested on its own: sequence then remanence, acquired cards, a card resumed at its step, late cards, pending cards, new cards, intervals of less than a day, the limit of the period.
- The progress of a distillation is tested on the count of waiting cards.
- The moves in a queue are tested on an in-memory database: to the head, to the end, to a place in the middle and shuffled with a seeded generator, each read back with ranks from 0 and the next card following. The arrival of a card is tested as pure logic: one card a day, with "Prioritize reviews", paused, without distillation, beyond two years.
- The two examples of "Prioritize reviews" are replayed on an in-memory database, with late and unanswered cards counted and reviews left in place.
- The service is tested on an in-memory database filled through the services, moving a fixed clock across days: activation, first batch, next days, 4am boundary, a week without pass (one batch, then one a day), an empty queue, a change of cards per day before and after the day's pass, pause.
- The "Distill" screen, the group page and Home are covered by screen tests with a capture; widget tests activate a distillation and adjust it from their screens, check that activating asks for notifications and goes on when they are refused, and check the waiting cards shown instead of the estimate during the global pause.
- The pauses are tested with the notification fakes: a paused distillation keeps its cards notified and their due dates, a pause of a week brings one batch on resume, the global pause holds every distillation, withdraws the notifications and plans only the next day's wake-up, moves the due dates by the days it lasted (none when it ends the same day, the days after the answer for a card answered during it), and leaves alone a distillation paused on its own.
- The notification at activation is tested with the notification fakes: after the slot, one pass notifies the first card and counts it; before it, nothing is notified and the wake-up of the slot stays planned. Screen tests activate from the group page after and before the slot, and with notifications refused, and check the notification shown and the drop in flight, then gone.
- The wake-up at the start of the day is tested with the fake alarm scheduler: the planned moment, the introduction done by the wake-up, and a wake-up firing late at restart, which notifies the batch at once.
- The review schedule section of the "Distill" screen is covered by screen tests: the default review schedule and its steps, "Edit", the picker opened from the name and "New schedule" with the choice read back from the database. Its end of sequence section is driven to change the remanence interval, then to learned, read back from the database with the line under it.
- The group page and the "Distill" screen of a paused distillation have captures; resuming from the screen is checked in the database.

## File mapping

- `lib/domain/distillation/` — the distillation, its settings, the rhythm and the queue rules.
- `lib/application/distillation/` — `DistillationService`, the progress of a distillation (`DistillationProgress`), the moves in a queue (`QueueService`), where a pending card stands (`QueueStanding`) and their providers.
- `lib/features/distillation/` — the "Distill" screen, its review schedule (`distillation_review_schedule_section.dart`) and end of sequence sections, the tile and the section of a group page.
- `lib/app/widgets/notification_drop.dart` — the drop sent from the "Start distilling" button when activating notifies a card.
- `lib/features/pauses/` — the global pause: its confirmation and Home's banner.
- `lib/data/repositories/distillation_repository.dart` — storage of the distillations; the queue itself is stored on the cards (`CardRepository`).
- `lib/data/repositories/pause_repository.dart` — the global pause: its start and the last day whose due dates it moved (`app_settings.paused_at`, `pause_shifted_day`).

## Technical details

The queue is not a table: a card is in the queue of its group when it is pending, at its `queuePosition`, ties broken by creation. A card joining the end takes the position after the last pending one. Introducing a card clears its position. A distillation row is keyed by its group, and deleted with it.

A distillation is paused by the start of its pause (`pausedAt`), shown on its page; `null` means running. A distillation row keeps only two days of progress: the last day processed (`lastAdvancedDay`) and the last day a batch came out (`lastBatchDay`, empty until the first batch). The next batch day is the day after the latter, which is why a change of settings needs no rewrite.

The estimates replay the rhythm without touching the database (`DistillationRhythm.forecast`): it walks the days until the queue is empty or the end of the period asked for (two years by default). With "Prioritize reviews", a `ReviewLoad` holds the reviews of the group by day: it starts with the cards already introduced, and takes in the reviews of each batch as it arrives. It walks each card through `SequenceEngine` with "Correct" answers, so the estimate follows the same sequence and remanence rules as a real answer. It needs the review schedule and the end of sequence of the group, which the screens read from the review schedule catalog.

A pause records nothing about the days it covers for the distillations: the pass simply skips a paused distillation, so the day of the last batch decides alone what the first pass after the pause owes: a single batch.

The global pause moves the due dates day by day rather than all at once when it ends. During the pause, the daily pass moves every due date by the days elapsed since the last day it moved them (`pause_shifted_day`), then records today. Ending the pause catches up on the days left in the same transaction. Moving them every day keeps Home, the group badges and the card sheets true while the pause lasts, instead of a pile of late cards growing until the end. It also needs no rule per card: a card answered during the pause simply moves with the others from the next day. A due date moves by calendar days at the same clock time, which keeps the daily slot across a daylight saving change. The pass runs at launch and at the daily wake-up the planner keeps during the pause, in a transaction, like the distillation pass.

The restart relies on `android_alarm_manager_plus`: it keeps every alarm it scheduled and schedules them again at boot, and Android fires at once an alarm whose moment has passed. The 4am wake-up missed while the phone was off is one of them.

The daily pass runs in a transaction and reads the distillation again inside it, because the app and a wake-up may run it at the same moment from two isolates; the day already processed makes the second pass a no-op.
