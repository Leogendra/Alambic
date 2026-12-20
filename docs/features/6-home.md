# Feature 6 — Home

Status: implemented (2026-11-26)

## Goal

Answer, on opening the app, the question "what is coming?": the cards of today, late ones first, then those of the next days, the new cards each group receives, and how many cards the coming month and year hold. Today offers to review its due cards in one session. Pulling the page down uncovers how many cards have been notified so far.

## Implementation overview

The Home tab is a single timeline, `HomeTimeline`, computed by `TimelinePlanner` from every card, the distillations and the global pause. It is recomputed whenever one of these changes and every minute, through the current moment.

### The timeline

The timeline covers seven [days](../lexicon.md#day): today and the six next ones. Today always shows, with "Nothing planned today." when it is empty; a later day shows only when something falls on it. It reads as an agenda, with no panel: a hairline starts each day, whose date sits on the left as a weekday and a number ("TUE 24"), today's on a badge filled in the accent colour. Under the date, a thin trait runs down towards the next day; the last one fades out, towards [what lies further ahead](#further-ahead). Today is named in capitals above its content, "TODAY"; the other days only have their date.

Each day lists its reviews card by card:

- an introduced card goes on the day of its [due date](../lexicon.md#due-date), or on today when it is [due](../lexicon.md#due), with "late" in red after its group when its due day is past; today's cards also give their time ("Capitals · 12:00");
- each card shows its front and its group, never its step; touching it opens its sheet;
- on its right, in a pill, the time left before its review: in hours today, rounded up ("3H" at 15:00 for 17:30), in days afterwards ("1D" tomorrow, up to "6D"). A late card, or one whose moment has passed, has none.

Late cards come first, then the others by moment. A card already answered today has left today, since its due date moved: today only shows what is left to do. Pending cards are not in the timeline.

### Review

While at least one card is [due](../lexicon.md#due), a "Review" button sits at the right of "TODAY", the same small button as "Review all" on a group page. It opens a [session](5-session.md) on every due card, of every group, earliest due first; the new cards of today are in it. It gives no count. A card answered earlier today and waiting for its moment, with its hours left, is not due and stays out. The button also shows during the global pause, since the cards stay reviewable from the app. When "TODAY" and the button do not fit side by side, with a large text, the button goes under it.

### New cards

New cards are never named. A day with new cards gets one line under its reviews, marked with a drop: the groups receiving them, each with its count ("Capitals 2  Spanish 1"). Touching a group opens it. The count is made of:

- the introduced cards never answered, on the day they are due (today when late);
- the cards the group's [distillation](8-distillation.md) should introduce that day, one batch a day from its last one; with "Prioritize reviews", the reviews of the group, those of its cards to come included, take the places of new cards ([Estimates](8-distillation.md#estimates)), so an announced arrival may slip.

The distillation arrivals have no delay.

A paused distillation announces no future arrival, and neither does any distillation during the global pause. The reviews of their cards stay on the timeline. During the global pause, their due dates move forward each day, so the cards that were due keep showing under today, without a notification.

### Further ahead

After the detailed days, under a dashed rule titled "Further ahead", two figures side by side: the cards within a month, from the 8th to the 30th day, and those within a year, from the 31st to the 365th ("8 cards within a month", "28 cards within a year"). The two windows do not overlap: the second does not include the first. Each counts the reviews planned then (one per card, at its due date) and the new cards expected, introduced cards never answered and distillation arrivals alike. They do not react to touch.

### Header

The title "Coming up" sits alone at the top. The global pause is started from Settings ([Feature 8](8-distillation.md#pause)), not from Home. During the pause, Home starts with "Paused since …", a line saying that neither notification nor new card arrives and that the due dates move forward one day for each day of pause, and a "Resume" button. The cards stay reviewable from the app.

There is no count of due cards on Home: "[Review](#review)" gives none.

### Cards seen

An easter egg: when the page is pulled down past its top, the list gives way and uncovers one more row of the agenda, in the past, with a clock icon: the number of cards notified so far ("1,284 cards seen", "Every card notified so far"). The row fades in with the pull and goes back with the list on release. The page bounces on every platform, so the gap exists on Android too.

A card counts once notified: answered at least once, or introduced with its first moment passed. A card still waiting in a queue, or introduced for a later moment, does not. "Seen" here is unrelated to the [acquired](../lexicon.md#acquired) ("Learned") cards of a group.

## Acceptance criteria

- [x] Today shows first, its date on an accent badge, with its late cards first, even when empty; the next six days follow when something falls on them.
- [x] A thin trait runs down from each date towards the next day, the last one fading out.
- [x] Each review shows its card's front and its group, without its step.
- [x] New cards show as one line per day listing its groups with their count, made of the introduced cards never answered and of the arrivals expected from the distillation; each group opens.
- [x] A paused distillation, or any during the global pause, announces no arrival.
- [x] Each review shows the time left before it, in hours today and in days afterwards, except when late or past.
- [x] The coming month and year give the total of reviews and expected new cards.
- [x] Pulling the page down uncovers the number of cards notified so far, and it goes back on release.
- [x] Home has no pause button; during the global pause, started from Settings, it offers to resume it.
- [x] While a card is due, "Review" beside "TODAY" opens a session on every due card, earliest due first, without a count; it is absent when no card is due, and shown during the global pause.

## Test strategy

- `TimelinePlanner` is tested as pure logic with a fixed moment: late cards first, empty days left out but today kept, pending cards left out, new cards counted per group, today's batch owed until the daily pass ran, batch days taken by the reviews of the group, paused distillation and global pause, the time left before each review, the totals of the coming month and year at their bounds, and the cards notified (answered, or introduced with their first moment passed).
- The arrivals of a distillation are tested on `DistillationRhythm` ([Feature 8](8-distillation.md#test-strategy)).
- The screen is covered by screen tests with a capture in light, dark and AMOLED black theme, in French and during the global pause, on the sample data partly answered, with a distilling group, by one of a distillation in progress, by one scrolled to the coming month and year, with a group distilling over several months, and by one pulled down on the cards seen. "Review" is tested on screen: the session it opens, on a late card then the cards due today in creation order, without a card answered today; its absence once every due card is answered; its presence during the global pause.

## File mapping

- `lib/application/home/` — `TimelinePlanner`, the timeline and its days, cards and arrivals, and its providers.
- `lib/features/home/` — the Home tab, its timeline and the counter of cards seen (`seen_counter.dart`, `SeenCounter`).
- `lib/app/widgets/` — `PullToReveal`, the page that uncovers a widget when pulled down, and `DashedDivider`.

## Technical details

"Review" reads `dueItemsProvider`, every [due](../lexicon.md#due) card earliest due first, which follows the current moment like the timeline: the button and the session it opens agree on what is due.

`todayStartProvider` derives the start of the scheduling day (4am) from the current moment but only changes once a day, so the streams built on it (the notifications of the day for the safeguards) are not rebuilt every minute.

`PullToReveal` lays the page out as a `ListView` with bouncing physics, whatever the platform, and reads how far the top is pulled from its scroll notifications. The revealed widget is only built while the page is pulled.
