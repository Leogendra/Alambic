# Feature 7 — Notifications

Status: in progress (2026-12-09)

## Goal

Make the notification the main way to review: a card arrives at the [daily slot](../lexicon.md#daily-slot), is answered with "Correct" or "Again", after revealing its answer or not, or with a typed answer, without opening the app, and the next review is planned at once. The app can instead gather the due cards of a group in a single grouped notification, mix the cards of every group, or spread its notifications over a time range. The cards come in a random order, fixed for the day, so that no order hints at the answer. Safeguards set in Settings keep the notifications outside quiet hours, gather those of a busy group into its grouped notification, and can spread the long intervals over the days around their due day. A notification swiped away can come back later the same day. A distillation, or everything, can be paused.

## Implementation overview

### Layers

The application decides what to notify and when; a platform layer decides how. Three interfaces, owned by the application, stand between them, so that iOS can become a second implementation without touching the rules:

- `AlarmScheduler` wakes the app up at a moment, app closed or not, and says whether it can do so at the exact minute;
- `NotificationPresenter` shows a card, replaces it with its answer, withdraws it, and lists the cards currently shown;
- `PlannedAlarmStore` remembers the wake-ups scheduled last time.

`lib/notifications/android/` implements them with `android_alarm_manager_plus`, `flutter_local_notifications` and `shared_preferences`. The texts of a notification come from `ReviewTexts`, which is not tied to a platform.

### Notification time and mode

The [notification time](../lexicon.md#notification-time) and the notification mode are set once for the whole app, in the Notifications category of Settings: "Notification time" ("Fixed time", 12:00 by default, or "Range", 9:00 to 18:00 when first chosen) and "Notification mode" ("One per card" by default, or "Grouped notification": one notification per group, whose cards can be chained in it, then "Mix the groups", off by default, described in [Order of the cards](#order-of-the-cards)). No group nor review schedule has its own. The end of a range never precedes its start, so a range does not run past midnight: a time that would break this order is not accepted, with a message ("The end of the range cannot come before its start.") and nothing saved, and the settings service rejects such a range whatever its caller. They are stored in `app_settings`, where the background tasks read them, and each change is saved at once and plans the wake-ups again.

A due date is a moment, written when a card is answered, so changing the daily slot would leave the dates already set at the old time. The settings service therefore moves every due date still to come that falls on the old slot to the new slot of the same day (`DailySlotMove`). A due date at another time of day comes from an interval of less than a day and keeps its moment; a due date already passed is left alone, the card being due anyway.

### Planning the wake-ups

`NotificationPlanner` listens to every schedule change: an answer, an introduction, a step changed by hand, a move in a queue, a deletion. Each time, it computes the next wake-ups from the [notification moments](../lexicon.md#notification-moment) of the scheduled cards, plus the start of the next day each running [distillation](8-distillation.md) has to process, and the slot of the next day for every card still due whose moment has passed, so that an ignored card is sent again even when nothing else wakes the app:

- one wake-up per distinct minute, a due moment with seconds (after a sub-day interval) being rounded up to the next minute;
- at most 48 wake-ups ahead, since each wake-up plans the next ones;
- only the difference with the previous planning is cancelled and scheduled.

A wake-up only says "look at what is due now". The content of the notification is read from the database when it fires, never fixed at planning time, so a card edited or answered meanwhile is shown as it is.

The planner also withdraws the notifications of cards that are no longer [due](../lexicon.md#due). A card reviewed in the app at 8:00 loses both its 12:00 wake-up, since its due date moved, and any notification already on screen. It never gets a duplicate notification.

### Notification moment

`DeliveryPlanner`, in the domain, decides when each scheduled card is notified. The moment is its due date, with three exceptions.

A card still due from an earlier day is notified again today, at the daily slot: its notification was ignored or swiped, or could not be shown that day. It never counts as an answer, neither a success nor a failure. "Notified" is therefore kept per day: a card notified yesterday and still due is notified again today, once.

Then, with a time range in one-notification-per-card mode: the cards due at the start of the range on a day are spread evenly over the range, in the [order of the day](#order-of-the-cards). With 4 cards and a 9:00 – 17:00 range, they arrive at 9:00, 11:00, 13:00 and 15:00; the moments are rounded down to the minute. A grouped notification stays at the start of the range, and so does a due date after an interval of less than a day, which keeps its own moment.

The spreading depends on the cards due that day: when a card is answered in the app before its notification, the others of the range move. A notification that moves to a moment already passed is shown at once, through a wake-up planned for the next minute.

Last, a card whose notification was swiped away today is notified again at its [swipe reminder](#remind-after-a-swipe), outside any spreading.

Home's timeline lists the same moments, so a range shows one line per notification.

### Safeguards

Three safeguards, stored together in the database (`NotificationGuards`), apply to every group. Each is set in Settings next to what it acts on: the smoothing at the top of the "Review schedules" screen, the quiet hours at the end of the "Notification time" screen, the auto grouping at the end of the "Notification mode" screen. The scheduler applies the first one to the due dates, `DeliveryPlanner` the second to the notification moments, the dispatcher the third:

- **Smooth due dates** (off by default): an answer giving an interval of 15 days or more may move its due day by 1 to 3 days, to the least busy day around it. The rule belongs to the scheduling ([Feature 1](1-scheduling.md#smoothing-long-intervals)). It lowers the peaks of long intervals, but bounds nothing: a day can still bring many cards, from short intervals, from cards missed earlier or from distillations, and auto grouping gathers them.
- **Quiet hours** ("Do not disturb", off by default, 22:00 to 08:00 once turned on): a notification falling inside is moved to their end, 23:10 to 08:00 the next morning. The hours may span midnight or stay within a day. A notification moved to the next morning keeps that moment even though its due day is over. While they are on, a notice under the time rows of the "Notification time" screen, and under the notification time of the onboarding, says when the fixed time, or part of the range, falls inside them, and at what time those notifications arrive instead (`NotificationGuards.overlapsQuiet`).
- **Auto grouping** (on by default, beyond 10): in one-notification-per-card mode, when a wake-up has more cards of a group to show than the threshold, the [grouped notification of that group](#grouped-notification) replaces their notifications. With the groups mixed, the threshold counts the cards of every group, and the grouped notification of every group replaces them. A card arriving later while that grouped notification is on screen, shown or chaining its cards, joins it instead of getting a notification of its own. It acts on the card notifications only: the Notification mode screen shows it in that mode alone, the grouped notifications announcing every card already.

Each of these screens saves a change of a safeguard at once and plans the wake-ups again. Turning the smoothing on or off moves no due date already set: it applies from the next answer.

### Remind after a swipe

Some users swipe a notification away to deal with it later, and the card then waits for the next day. "Remind after a swipe", a row of Settings › Notifications under the notification mode, brings it back after a delay instead: off by default, or 15 min, 30 min, 1 h, 2 h or 4 h, chosen in a dialog. The row says "A swiped notification comes back after this delay."

A swipe records nothing: the step and the due date stay, and the card is still due. The [swipe reminder](../lexicon.md#swipe-reminder) shows it again, with a sound, the delay after the swipe. Each swipe puts it off again by the delay, as many times as the user swipes. What comes back depends on what was swiped:

- a card notification, its answer shown or not: that card;
- a card chained in a grouped notification, or the grouped notification itself: every card left in it, which comes back as a grouped notification.

The reminder is dropped when it would fall after the end of the [day](../lexicon.md#day) or inside the quiet hours: the card then comes back at the daily slot of the next day, as without the option. A card answered in the app before its reminder is not notified again. Turning the option off drops the reminders already set. A notification the app closes itself (answered in the app, taken over by a grouped notification, withdrawn by the global pause) is not a swipe; neither is touching it.

### Pauses

The pause of a distillation only holds back its new cards ([Feature 8](8-distillation.md#pause)): every introduced card keeps being notified, and no due date moves.

The global pause stops the notifications. Starting it withdraws every notification on screen, card notifications and grouped notifications alike. While it lasts, the planner keeps a single wake-up, at the start of the next day, and a wake-up shows nothing. That wake-up only runs the daily pass, which moves the due dates forward ([Feature 8](8-distillation.md#pause)), so that the dates stay true even with the app closed. A card answered in the app during the pause gets its new due date, and no notification comes for it until the pause ends. At the end, the wake-ups are planned again from the moved due dates.

### Showing a card

When the app wakes up, `NotificationDispatcher` first runs the daily pass of the distillations, which may introduce cards, then shows one notification per card whose notification moment has come and that was not notified yet for this due date, then marks it notified and plans again. A notification that could not be shown at its moment, the phone being off or the alarm held back, is shown as soon as the app wakes up, whatever the delay. During the quiet hours it waits for their end; when that end falls on the next day, the card comes back at the slot of that day, like an ignored one.

The same pass can be run by the app itself, without waiting for a wake-up. Activating a distillation does so when the first batch is already due, so that its notification does not wait for the next minute ([Feature 8](8-distillation.md#activating)). The pass tells the app how many cards it notified, which is what lets the activation play its animation only when a notification went out.

The notification shows the name of the group in its header, beside the name of the app, the asked face as its title (no title for a face that is an image alone), and three buttons, "Again", "Reveal" and "Correct": "Again" and "Correct" in the order of the answer buttons of a session, "Reveal" between them. It shows nothing else: neither the step, nor the asked side. The texts are in the language of the app ([Feature 0](0-foundation.md#language-and-theme)), read from the interface preferences by each background task.

The asked face follows the [asked sides](../lexicon.md#asked-sides) of the group. When they are random, it is drawn when the notification is shown, one chance in two, and each chained card of a grouped notification draws its own. The face drawn travels in the payload, so that the answer revealed and the typed answer are read against the other face.

### Order of the cards

The cards notified at the same moment come in a random order, so that neither their creation, nor their group, nor the alphabet hints at the answer. The same order spreads the cards of a time range and chains the cards of a grouped notification. By default, the groups stay apart: the groups come one after the other, in a random order, each with its cards in a random order. With "Mix the groups", every card takes its own place, whatever its group, and a single grouped notification gathers every group.

The order is drawn once per [day](../lexicon.md#day) (`NotificationOrder`). The planning, the wake-ups and the chain compute it again and again, and must agree: a new draw each time would move the moments of a time range and could skip a card or show it twice. Each card is therefore ranked by a hash of the day and its id, and each group by another hash of the day and its id, rather than by shuffling the list. A card answered leaves the list without moving the others. The session opened by touching a notification keeps its own order.

### Showing a card's image

When the asked face has an image, the expanded notification shows it in the Android *BigPicture* style, with the face above; the collapsed notification shows the text and the image as a thumbnail on the right, which the expanded one does not repeat. Once revealed, or after a typed answer, an answer face with an image shows it the same way, under the answer, or alone when the face has no text. A face that is an image alone adds no text to the answer. As the asked face, it has the title "Expand to see the image" when collapsed, until revealed, and no title once expanded. The presenter reads the file from the image store; a file gone shows the text alone, with no such title, and nothing for a face that is an image alone.

### Answering from the notification

The buttons are handled in a background isolate, app open or not, by `NotificationActionHandler`. The answer goes through `ReviewService`, exactly like an in-app session ([Feature 5](5-session.md#answer)), with the notification as its source:

- "Correct" and "Again" record the answer and replace the notification in place, silently, with the delay it gave as the title: "Correct, next in 3 d", "Missed, next in 10 min", or "Correct, card learned". The group stays in the header, and the answer face of the card (its text and its image) is shown under the title, whether "Reveal" was pressed or not. The delay is counted in [scheduling days](../lexicon.md#daily-slot) when the card comes back on a later day, else in minutes or hours. The notification closes by itself after 5 seconds. A chained card gives way to the next one instead;
- "Reveal" replaces the notification in place, without sound or vibration, with the answer face (its text alone, "Lima", and its image) under the asked face, and the buttons "Again", "Hide" and "Correct", each in its place. "Again" and "Correct" then behave as above; "Hide" asks the card again in place, silently, with its first buttons. Nothing is recorded until "Again" or "Correct" is pressed: a revealed notification swiped away is an ignored one, and the card stays due, until the next day or its [swipe reminder](#remind-after-a-swipe);
- a card deleted meanwhile only closes the notification.

### Touching a notification

Touching the body of a notification opens a session in the app ([Feature 5](5-session.md)): notifications save time, they do not keep the user out of the app, and whoever touches one can review at once everything waiting for them.

- A card notification: that card, asking the same face as the notification, then every due card of the app.
- A card chained in a grouped notification: that card, then the due cards of its group, then the others.
- A grouped notification, or its "Open the app": the due cards of the group, then the others.
- A card chained in the grouped notification of every group: that card, then every due card.
- The grouped notification of every group, or its "Open the app", the verdict of a typed answer and the line left by an answer, whose card is already answered: every due card.

The due cards are the ones a session counts as [due](../lexicon.md#due) today, earliest due first, each asked face drawn at the opening; the touched card is not asked twice. A card that is not due is answered as a bonus review. The session opens above the root screen, closing the screens opened on it; when nothing is left to review, the app opens where it was, without a session.

### Typed answer

In a group with the [typed answer](../lexicon.md#typed-answer) option, the buttons are "Again", "Reveal" and "Answer": "Answer" takes the place of "Correct" and opens a text field in the notification. "Again" and "Reveal" behave as on any card, and "Hide" brings the typed answer back. A card whose answer face has no text gets the usual buttons, having nothing to compare with.

The typed answer is compared with the answer face by `TypedAnswerMatch`, in the domain, through `ReviewService.answerTyped`, which a session uses too ([Feature 5](5-session.md#typed-answer)):

- case, accents, spaces, hyphens and apostrophes are ignored: "port au prince" is "Port-au-Prince", "coeur" is "cœur";
- one typo is forgiven: a letter missing, added or replaced, or two neighbouring letters swapped;
- no typo is forgiven on an answer of fewer than 4 characters, nor on a digit, so that "Lia" is not "Lim" and "1788" is not "1789".

An accepted answer is recorded as "Correct", one that is not accepted as "Again" (missed). In both cases the notification is replaced, silently, by one like the one "Correct" and "Again" leave: "Correct, next in 1 d" for an accepted answer, with or without a typo, and "Missed (Lima), next in 1 d" for one that is not accepted, which names the expected answer in its title. Under the title, the group stays in the header and the expected answer is shown, text and image, whether it was accepted or not. A bonus review shows "Correct" or "Missed (Lima)" alone. The notification closes by itself after 5 seconds; on a chained card it waits instead for "OK", which moves on to the next card.

### Grouped notification

In grouped notification mode, every group announces its due cards with a single notification, "Capitals: 5 cards to review", with no text under the title, and two buttons, "Open the app" and "Start here". `GroupedReminders` builds it: the dispatcher marks each due card as notified, as usual, then shows the grouped notification of its group instead of a notification of its own, the groups in the [order of the day](#order-of-the-cards).

With the groups mixed, a single grouped notification gathers every group, "12 cards to review", naming each group with its number of cards under the title: "Capitals (2), Spanish (5)". It has the same buttons, and chains the cards of every group.

In one-notification-per-card mode, the same grouped notifications, of a group or of every group, gather the cards beyond the [auto grouping](#safeguards) threshold. Shown, a grouped notification takes over the notifications of its cards still on screen, those of an earlier moment included: they close, and the grouped notification counts them.

The count is the number of cards of the grouped notification whose notification moment has passed. When it changes because a card was answered in the app, the planner refreshes it without ringing again, and closes the grouped notification once no card is left. A grouped notification the settings no longer offer, after the groups are mixed or kept apart again, closes the same way.

The grouped notification offers two ways to review its cards, with nothing to set:

- open the app: touching the notification or "Open the app" opens a session on the due cards of the group, then the others, or on every due card for the grouped notification of every group;
- chain the cards: "Start here" replaces the grouped notification with the first card, in the [order of the day](#order-of-the-cards). Each answer replaces it with the next card, with its group and the cards left, "Capitals · 3 to review", as its header and the same buttons as a card notification, "Reveal" included; there is no room left for a button opening the app. The "OK" of a typed answer's verdict moves on. The notification closes after the last card. A chained card answered in the app gives way to the next one.

### Exact alarms, restarts and permissions

Exact alarms need a permission that Android 14 refuses by default. Without it, wake-ups are scheduled as inexact alarms, which Android may deliver a few minutes late, and the "Notifications on time" row, under "Permissions" in Settings › Notifications, offers an "Allow" button opening the system page. Once allowed, the row only says so, with a check mark: the permission is asked once and never offered back. Back in the app, the permission is read again and, when it changed, every wake-up is scheduled again with the new precision.

The notification permission has its own row above it, "Notifications". Refused, no notification shows, and the row offers an "Allow" button opening the system page of the app's notifications: after two refusals, Android 13 no longer shows its dialog, so the system page is the only way back. Once allowed, the row only says so, with a check mark. Back in the app, the permission is read again; wake-ups go on while it is refused, so nothing is scheduled again.

Wake-ups survive a restart of the phone: the alarm plugin restores them at boot, and a wake-up whose moment passed while the phone was off fires right away, showing everything late. A missed 4am wake-up of a distillation fires the same way, so the day's batch arrives at restart ([Feature 8](8-distillation.md#rhythm)). Every launch of the app also schedules all wake-ups again, since a force-stop loses them.

The notification permission of Android 13 and exact alarms are both asked on the third welcome screen ([Feature 10](10-onboarding.md)), which also shows a test notification on demand: "What is the capital of Peru?" from a "Capitals" group, with the buttons of a card notification and tied to no card. The last row of Settings › Notifications, "Test notification", shows the same one at any time, under a single line saying that answering it records nothing. It sits under "Permissions" with the notifications and the exact alarms, since it checks that the permissions let a notification show. Both ask for the notification permission first, since without it nothing would show. "Reveal" shows "Lima" and "Hide" asks again, as on a card; "Correct" and "Again" record nothing and show what they would do to a card at its first step, with the delays of the welcome screen ("Correct, next in 2 d", "Missed, next in 1 d"), above "Lima". A user who refused can still allow both from Settings.

## Acceptance criteria

- [x] An introduced card is notified at the [daily slot](../lexicon.md#daily-slot), without the app being open.
- [x] The notification shows the name of the group in its header and the asked face, nothing else, with "Again", "Reveal" and "Correct".
- [x] A face with an image shows it in the expanded notification, and as a thumbnail when collapsed; so does an answer face with an image once revealed. An asked face that is an image alone is titled "Expand to see the image" when collapsed.
- [x] "Correct" and "Again" record the answer from the notification, revealed or not, and replace it with the next review ("Correct, next in 3 d", "Missed, next in 1 d") above the answer face, even when it was not revealed; it closes by itself, a bonus review only closes it.
- [x] "Reveal" shows the answer alone in place, silently, with "Again", "Hide" and "Correct", and records nothing; "Hide" asks the card again, silently.
- [x] A notification replaced in place (answer shown or hidden, next review, verdict, next chained card, new count) keeps its place in the drawer; a notification that rings comes on top.
- [x] A card reviewed in the app before its slot is not notified, and a notification already shown is withdrawn, however many other notifications are on screen.
- [x] A notification that could not be shown at its moment is shown when the phone is back on, whatever the delay, outside the quiet hours.
- [x] A notification ignored or swiped is sent again the next day at the [daily slot](../lexicon.md#daily-slot), without any effect on the step.
- [x] With "Remind after a swipe" set, a swiped card notification or grouped notification comes back after the delay, at each swipe, the same day and outside the quiet hours; a card answered meanwhile does not come back. The option is off by default.
- [x] Without the exact alarm permission, wake-ups are still planned as inexact alarms, and Settings offers to allow exact alarms.
- [x] Without the notification permission, Settings says so and opens the system page of the app's notifications.
- [x] Wake-ups are planned again after a phone restart and at each launch.
- [x] With the typed answer option, the card is answered in a field of the notification; the buttons are "Again", "Reveal" and "Answer"; the comparison ignores case, accents and spaces and forgives one typo, then the verdict is shown ("Correct, next in 1 d", "Missed (Lima), next in 1 d") above the expected answer, and closes by itself.
- [x] The test notification, from the onboarding or from Settings, has the buttons of a card notification; they record nothing.
- [x] In grouped notification mode, the due cards of a group are announced by one notification with their count, which opens a session starting with them.
- [x] "Start here" chains the cards of the grouped notification inside the notification, answered one after the other with the buttons of a card notification.
- [x] A grouped notification follows the answers given in the app, and closes when no card is left.
- [x] With a time range, the cards of the day are notified one by one, spread evenly over the range; a grouped notification arrives at the start of the range.
- [x] A time range whose end would precede its start cannot be entered.
- [x] A notification falling in the quiet hours arrives at their end; the quiet hours are off by default.
- [x] With the quiet hours on, the "Notification time" screen and the onboarding warn, in a notice, when the notification time falls inside them and say when those notifications arrive.
- [x] In one-notification-per-card mode, beyond the auto grouping threshold, the notifications of a group at a moment are replaced by the grouped notification of the group, or of every group when they are mixed, counted over every group; the grouped notification closes the notifications of its cards, and a later card joins it while it is on screen; the auto grouping is offered in that mode only.
- [x] The cards of a moment, of a time range and of a chain come in a random order, fixed for the day, the groups one after the other.
- [x] With "Mix the groups", the cards of every group come in one random order, and the grouped notification mode shows a single grouped notification for every group.
- [x] Touching a notification opens a session: its card, or the due cards of its group, first, then every due card.
- [x] The safeguards are set in Settings, the quiet hours with the notification time, the auto grouping with the notification mode and the smoothing of the due dates with the review schedules; the smoothing and the quiet hours are off by default.
- [x] The notification time and the notification mode are set once in Settings and apply to every group; a new daily slot moves the due dates set at the old one.
- [x] The pause of a distillation changes no notification and moves no due date.
- [x] The global pause withdraws the notifications on screen and shows none until it ends.

## Test strategy

- The timing rules (shown once, however late, wake-ups rounded and capped), the notification moments and the typed answer comparison are tested as pure domain logic.
- The planner, the dispatcher and the action handler are tested together on an in-memory database, through the same providers as the app, with in-memory fakes of the three platform interfaces that behave like an alarm manager and a notification shade.
- Each button is tested through the action handler: "Correct" and "Again" record and leave the answer and the next review, a bonus review closes; "Reveal" and "Hide" show and hide the answer silently and record nothing, then "Correct" or "Again"; the typed answer with its verdict, "Again", "Reveal" and "Hide"; "Reveal", "Hide" and "Again" on a chained card; the buttons of the test notification, which record nothing.
- The order of the cards is tested as pure domain logic: the same all day whatever the order of the cards given, not the order of creation, different from one day to the next, the others kept in place when a card leaves, the groups kept together unless mixed. The tests of the planner, the dispatcher and the chain compute the expected order with it rather than writing it down.
- The notification texts and the payload carried by a notification, including what a touched notification opens, are tested without a device.
- The content of the session opened by each kind of notification is tested on an in-memory database with a fixed clock: its card or group first, then every due card, earliest first, without repeating the touched card.
- The notification and exact alarm rows are tested on screen, each with a capture of the refused state, and so is the test notification row, allowed and refused; the notification time and notification mode screens have captures too, and their changes, the quiet hours, the mixed groups and the auto grouping included, are checked in the database.
- Moving the due dates to a new slot is tested as pure domain logic, then through the settings service on an in-memory database.
- The swipe reminder is tested as pure domain logic (its moment, dropped after the end of the day or in the quiet hours, over once the card is notified again), then on an in-memory database: a swipe is simulated by removing the notification from the fake shade and telling the application, since only the platform detects it.
- The Android implementation itself (alarm plugin, notification plugin, background isolates) is not covered by automated tests: it is checked on a phone.

## File mapping

- `lib/domain/notifications/` — when each card is notified, when to show a grouped notification and when to wake up.
- `lib/domain/reviews/typed_answer_match.dart` — comparison of a typed answer.
- `lib/application/notifications/` — the platform interfaces, the planner, the dispatcher, the grouped notifications, the action handler and their providers.
- `lib/notifications/` — notification texts and the store of planned wake-ups.
- `lib/notifications/android/` — Android implementations, wiring, background entry points and the record of the payloads shown.
- `lib/features/settings/` — the Notifications screen, with the swipe reminder, notification, exact alarm and test notification rows, the "Notification time" (`notification_time_screen.dart`) and "Notification mode" (`notification_mode_screen.dart`) screens, with the quiet hours and the auto grouping.
- `lib/data/repositories/notification_settings_repository.dart` — the notification time, the mode, the swipe reminder delay and the safeguards.
- `lib/app/shell/main_shell.dart` — opens the session of a touched notification.
- `lib/main.dart` — initialisation and planning at launch.

## Technical details

The alarm id of a wake-up is its minute since the epoch, so two plannings agree on the id of a moment without sharing state. The notification id of a card is its card id; the grouped notification of a group uses the negative id `-1 - groupId`, the grouped notification of every group 2,000,000,000, and the cards chained in a grouped notification take its id, so that each one replaces the previous. A notification carries its key (card, chained card, prompt or answer, the [asked side](../lexicon.md#asked-side), or the group, or every group, and count of a grouped notification) in its payload, which is how the planner finds the notifications shown and how a pressed button finds what it answers. Android lists the notifications on screen without their payload, so the presenter writes each payload into the preferences (`ShownPayloadStore`), by notification id, before showing the notification. Listing the notifications shown means reading the ids Android reports and looking each one up in that record; the entries of closed notifications are dropped at the same time. The preferences are read by every isolate, so the app and the background tasks see the same record. The notification that gathered a busy moment in earlier versions used the id of the grouped notification of every group, and its payload is read as that grouped notification: still on screen after an update, it is refreshed, then replaced, like any grouped notification.

"Open the app" and touching a grouped notification launch the app instead of a background isolate: the plugin hands the response to the running app, or to the launch details when the notification started it. `notificationTargetsProvider` turns both into a stream of `NotificationTarget`, read from the payload, which the main shell follows each time it is built (again after the onboarding is replayed): only its first listener gets the launch target; `NotificationSession` turns a target into the items of the session. The due cards are read from the database, not from the screens' providers, which are still loading when a notification launches the app.

No answer button lets the plugin close the notification, so that the answer, the verdict, the next review or the next card replaces it in place. The next review and the verdict carry a payload that is not a prompt, so the planner never withdraws them; Android removes them after their timeout (`timeoutAfter`). A notification whose answer is shown or hidden is silent and alerts only once (`ReviewPrompt.alert`); it stays a prompt in its payload, so that the planner withdraws it like any other once its card is answered in the app. An answer given from the notification tells the planner too, which would see a prompt whose card is no longer due and withdraw it, or show the next chained card, before the handler replaces it. The handler therefore takes the notification out of the prompts before recording the answer (`NotificationPresenter.markAnswered`); only the payload recorded in `ShownPayloadStore` changes, so nothing moves on screen. Android draws the buttons itself, in the order given: their look, spacing and separators are the system's.

The drawer sorts the notifications of the app by their `when`, the most recent first, and Android sets it to the time of each update unless the app gives one. Every notification is therefore shown with an explicit `when`. One that alerts only once replaces a notification on screen, so it takes the moment that notification was first shown, recorded beside its payload in `ShownPayloadStore`, and keeps its place. One that alerts takes the current system time and comes on top, a card notified again while its notification is still on screen included. The moment is the system time, not the injected clock, because Android ignores a `when` in the future. A payload recorded without its moment is still read; its notification takes the current time at its next update.

A card notification and a grouped notification are shown with a `dismissIsolate`, so that the plugin starts a background isolate when the user swipes one away, app closed or not, with the payload of the notification. Android only reports a swipe, "Clear all" included; a notification the app cancels or that is touched is not reported, which is why the planner can withdraw notifications without bringing them back. `SwipeReminders` writes the moment of the reminder in `flashcards.remind_at`, then plans again. A reminder is pending while `remind_at` is later than `notified_at`: notifying the card again moves `notified_at` past it, and an answer clears `notified_at`, so no other write is needed to end it. The delay is stored in `app_settings.swipe_reminder_minutes`, `null` when off.

The test notification has its own id, 2,000,000,001, and a payload marked as a test that every other decoder ignores, so touching it opens no session. Its buttons reach `NotificationActionHandler.handleTest`, and the presenter rebuilds it from the strings of the onboarding, in the language of the app. The text typed in the field reaches the background isolate in the `input` of the notification response.

`android_alarm_manager_plus` drops an exact alarm without the permission instead of falling back by itself: the scheduler asks for an exact alarm only when `canScheduleExactNotifications` says it is allowed.

The background isolates open the database with the same shared connection as the app, so the screens of an open app follow an answer given from a notification.

## Constraints

- The application layer never imports a notification or alarm plugin: only `lib/notifications/` does.
