# Feature 10 — Onboarding

Status: implemented (2026-12-12)

## Goal

On the first launch, explain the app in a sentence, get the permissions without which nothing is notified, and lead the user to create a first group, empty or ready-to-use. After that, the app always opens on its tabs.

## Implementation overview

`AlambicApp` shows the welcome screens until they have been gone through once, then the tabs. Whether they were is an [interface preference](#interface-preferences), read before the first frame so that the app never flashes the wrong screen.

The three screens follow each other with a button at the bottom, under a row of dots that shows where the user is. At the top, "Back" returns to the previous screen (the system back does too), and "Skip" ends the onboarding from any screen, as on the last one. A swipe to the left also goes to the next screen, and a swipe to the right to the previous one. The screens slide in a `PageView` and the button, "Back" and the system back slide them too, at once when the system asks for no animation. The dots and the button stay fixed under the screens: they change when the screen passes half-way. A swipe past the first or the last screen only bounces: it never ends the onboarding, so that the permissions are not skipped by mistake. While "Allow notifications" asks for them, the screens do not slide. Each screen puts its illustration first, then its title and its text, centred in the height:

1. **The principle**: "Learn little by little, keep it for good.", and "Alambic brings back each card at the right moment.", under "One card, multiple reviews": a line of dots for the start of a card ("Start") and its reviews after 1 day, 2 days, 1 week and 1 month, not to scale, and "Each correct answer spaces out the next review."
2. **The distillation**: "Distill what you learn, one drop at a time.", under "197 cards, one a day": the cards of the [ready-to-use group](#ready-to-use-group) as a pile, then a dot for each day of a week from Monday, and "Learn the cards at your own pace rather than all at once." The number is the ready-to-use group's, so the illustration waits for its cards to be read. The screen explains what [distilling](../lexicon.md#distillation) does before the user meets the word on the group page.
3. **Notifications**: "You review straight from the notification.", under a card notification with its three buttons spread along its bottom, "Again", "Reveal" and "Correct", then two rows:
   - "Notification time", the one saved (12:00 by default). A time picked becomes at once the fixed time of the app's [notification time](../lexicon.md#notification-time), so that "Skip" keeps it. A notice under it says when that time falls in the [quiet hours](7-notifications.md#safeguards), which a fresh install has off: it shows only when the onboarding is replayed.
   - "Test notification", which shows at once the card notification of the illustration, "What is the capital of Peru?" in the group "Capitals". It asks for the notification permission first, since without it nothing would show. The notification is tied to no card but has the buttons of a real card notification ([Feature 7](7-notifications.md#exact-alarms-restarts-and-permissions)): "Reveal" shows "Lima" and "Hide" asks again, "Correct" and "Again" show what they would do, with demonstration delays, and record nothing. Touching it opens the app on Home.

   The button of the screen, "Allow notifications", asks for the notification permission (the Android 13 dialog), then opens the system page of exact alarms when they are refused, and ends the onboarding without waiting for the user to come back from it. Both can be refused: the app still works, with Settings offering both again ([Feature 7](7-notifications.md#exact-alarms-restarts-and-permissions)).

"Allow notifications" on the last screen marks the onboarding as done and opens the tabs on Groups, with "New" pointed out: the whole screen is lightly dimmed but "New", framed in the accent colour, with "Tap New to create your first group: an empty one, or a ready-to-use one." under it. It arrives in motion, so that the dimming reads as laid over the tab rather than as part of its layout. The tab first shows undimmed for a quarter of a second. Then the dimming comes in while the frame closes onto "New" from 1.4 times its size, and the message rises under it. Until the user touches the screen, a ring goes out of the frame every 1.6 seconds, to show that "New" waits for a touch. When the system asks for no animation, the dimming only fades in, and nothing moves. Touching "New" opens its usual choice, an empty group, a ready-to-use group or a group file ([Feature 11](11-ready-groups.md#choosing-a-ready-to-use-group)). Touching anywhere else, or going back, only lifts the dimming. It shows once: it is held in memory by a notifier (`newGroupTourProvider`), which the Groups tab clears when it shows it, so an app closed before it is gone does not show it again. "Skip" on any screen marks the onboarding as done and leaves the user on Home, without "New" pointed out and without asking the permissions when they were not reached. The onboarding creates no group.

### Ready-to-use group

The distillation screen counts the cards of one [ready-to-use group](../lexicon.md#ready-to-use-group) ([Feature 11](11-ready-groups.md)): the capitals of the world, 197 cards, in the language of the app, or in the first language of the theme when it is not written in that of the app. The onboarding does not create it.

### Interface preferences

The preferences of the interface on this phone (whether the onboarding was done, the [language and the theme](0-foundation.md#language-and-theme)) live in shared_preferences, not in the database: they are not part of the review data and stay out of the export ([Feature 9](9-backup.md)). They are loaded once by the entry point, and by each background task for the language of the notifications, then held by a Riverpod notifier, which saves each change.

### Replay

A debug build shows a "Development" panel at the end of Settings, whose "Replay the onboarding" row shows the three screens again, in place of the tabs. It only clears the preference above. A release build has no such row.

## Acceptance criteria

- [x] The first launch opens on the three welcome screens; later launches open on the tabs.
- [x] The second screen shows the number of cards of the ready-to-use group.
- [x] The third screen asks for notifications, then for exact alarms only while they are refused, with a single button, and sets the fixed notification time of the app.
- [x] "Test notification" shows at once a card notification tied to no card, after asking for notifications; refused, it shows nothing.
- [x] The onboarding creates no group. Going through it opens the Groups tab with "New" pointed out, once; touching "New" opens its choice, touching elsewhere only lifts the dimming. "Skip", from any screen, opens Home without it.
- [x] "New" pointed out arrives after a pause, its frame closing onto it, then rings until the screen is touched. With animations disabled by the system, it only fades in.
- [x] "Back" returns to the previous screen, from the second one on.
- [x] A swipe goes to the next or the previous screen; past the first or the last one, it does nothing.
- [x] The notification permission is not asked at launch anymore.

## Test strategy

- The whole path is driven on the real app widget, over an in-memory database and in-memory replacements of the notification permissions and of the preferences: first launch versus later launch, both permission requests, the test notification allowed and refused, no group created and "New" pointed out at the end, touched or dismissed, skip from the first and the last screen opening Home, back, swipes both ways and past either end, and the preference saved at the end.
- The pointer is also tested alone, over a plain screen: the message hidden during the pause then shown, the ring still going after its arrival and stopped once touched, the result of a touch on and off the target, and nothing moving when the system asks for no animation. The path through the app waits a fixed time for the pointer to arrive, since its ring never lets the screen settle.
- The time given on the third screen is tested on `NotificationSettingsService`: it becomes the fixed time of the app, and the due dates set at the old time move to it.
- Each screen, and "New" pointed out, is covered by a screen test with a capture in English, the first one in dark theme too and the third screen in French too.
- The Android notification itself is not covered by a test: it is checked on a device.

## File mapping

- `lib/features/onboarding/` — the three screens, their shared layout, and the screen that slides them under the dots and the button.
- `lib/application/onboarding/` — whether the Groups tab points out "New" once the tabs show.
- `lib/app/widgets/spotlight_route.dart` — the dimming around "New", its arrival and its ring.
- `lib/data/preferences/` — interface preferences and their shared_preferences store.
- `lib/application/preferences/` — the notifier holding the preferences, and its providers.
- `lib/app/alambic_app.dart` — chooses between the welcome screens and the tabs.
