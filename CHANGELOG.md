# Changelog

All visible changes to Alambic are listed here. Format: [Keep a Changelog 1.0.0](https://keepachangelog.com/en/1.0.0/). Alambic follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.5.0] - To be released

### Added

- Decks from Anki can now be imported, with their images: "New" in the Groups tab, then "Import groups", takes the `.apkg` and `.colpkg` files of Anki and AnkiDroid. A file exported with "Support older Anki versions" is refused: export it again without that option. When a file holds several decks, a screen lets you choose which ones to import, and under which names. Sounds, formatting and progress are not imported, and a card and its reverse make one card.
- "Import groups" also takes a `.csv` or a `.txt` file split into columns, which Flashcards World, other flashcard apps and every spreadsheet can write. A preview shows the first cards, and lets you change the separator and the columns of the front and the back. The first line of a `.csv` file is taken for titles, unless you switch it off.
- The bulk add recognises a text copied from Quizlet or from a spreadsheet, and splits it at its tabs.

### Changed

- "Import a group" is now "Import groups". It first lists the formats and the apps it can import from, and the file picker shows every file, not only the `.zip` ones.

## [1.4.0] - 2026-12-23

### Added

- The welcome screens of the first launch now follow a swipe: to the left for the next screen, to the right for the previous one. "Next" and "Back" slide them too.
- "Review", beside "Today" on Home, opens a session on every card due today, of every group, the oldest due first. It shows while a card is due, without a count. Before, a swiped notification left only "Review all" of a group, which also asks the cards that are not due.
- A "Feedback" panel in Settings. "Contact us" lets you report a bug, suggest a feature or ask a question, by email or as a GitHub issue. The email carries the version of the app. "Rate on Google Play" and "Support on Ko-fi" open their pages.
- The About panel of Settings now also links to the privacy policy and lists the open-source licenses of the app.

### Changed

- Deleting a card or a review schedule is now shown in red, in its menu and in its confirmation. The confirmation of a group deletion is red too.
- The menu of a card and of a review schedule now opens under its button, instead of over it.

### Fixed

- The card search of the Groups tab now ignores accents, and the case of accented letters: "chisinau" finds "Chișinău", and "Égypte" finds "egypte". The typed answer also accepts more accented letters, such as "ł", "ș" and "ő".
- The results of the card search no longer flicker while typing.

## [1.3.0] - 2026-12-15

### Added

- After an update, a sheet tells what is new in the installed version, once. "What's new" in the About panel of Settings shows it again. A new install and a launch from a notification do not show it.
- The card search of the Groups tab has an "x" at the right end of the field, which clears the text at once.
- A group can now be given to someone else as a file. "Export the group" and "Share the group", at the bottom of the group settings, send its cards in order, with their images, but not how you learned them. "New" in the Groups tab has a third choice, "Import a group", which creates a group from such a file. If the name is already used, it asks for another. A file over 50 MB, or that holds over 100 MB once unzipped, is refused. Its images are scaled down to 1600 px, as an image picked from the gallery.
- "Flags" joins the ready-to-use groups, in English and French: the flag of each country on the front, its name on the back, for the world or one continent.
- A backup exported from an earlier version of the app imports into a later one. A backup from a later version is still refused.
- "Mix the groups", in Notification mode, sends the cards of every group in one random order, and makes a single grouped notification for every group.
- "Remind after a swipe", in Settings › Notifications, brings a swiped notification back after a chosen delay, the same day, instead of the next day. It is off by default.
- "AMOLED black", in Settings › Display, puts the dark theme on a pure black background, for OLED screens. It is off by default.
- The capitals ready-to-use group now also comes one continent at a time: Africa, America, Asia, Europe and Oceania. "New" in the Groups tab offers "Ready-to-use group", a page of these groups by category, in the language of your choice, picked at the top right. A ready-to-use group then lets you pick the continent, and previews the group before creating it.
- "Start distilling" now sends the first notification at once when the daily time has already passed, and a drop flies from the button to the top of the screen, as if it sent it. Before, the notification came up to two minutes later, with nothing to say so.
- Nine more ready-to-use groups, in English and in French: US state capitals (all states or by region), US presidents, chemical symbols and atomic numbers (all elements or by group of periods), Morse code, braille, the NATO alphabet, zodiac signs and Greek gods. Four more are in French only: French regional capitals, French departments and their prefectures (all of France or by zone), and French presidents.

### Changed

- The onboarding no longer creates the capitals group. It now has three screens, then opens the Groups tab and points out "New", to create an empty group or a ready-to-use one.
- Ready-to-use groups are now named after their continent: the capitals of the world are "Capitals · World", or "Capitales · Monde" in French. A group created earlier as "Capitals" keeps its name and its cards.
- Notifications now come in a random order, which changes every day, group after group, instead of the order in which the cards were created. "Start here" chains the cards in that order too.
- The notification that replaces a busy moment now offers "Start here" to chain its cards, like a grouped notification. Auto grouping only applies to "One per card" and is hidden in grouped notification mode, where it had no use.
- Auto grouping now counts the cards of each group, and gathers them in a notification of their group, unless "Mix the groups" is on. It closes the notifications of those cards already shown, and a card arriving later while that notification is shown joins it.
- Every grouped notification now offers "Open the app" and "Start here", which chains its cards in the notification. The "When the reminder is tapped" choice of the Notification mode screen is gone, and its description says how to chain the cards.
- A card face that is an image alone no longer reads "Image" in the lists: the line is left out and the image shows as a thumbnail, also in the home timeline and when reordering the queue.
- A notification now shows the image of the card as a thumbnail when collapsed. When the asked face is an image alone, its title reads "Expand to see the image" instead of being empty.
- The capitals ready-to-use group now holds the 193 members of the United Nations, Vatican City, Palestine and Kosovo: 196 countries.
- Presets are now called review schedules, and the Schedule setting is now Notification time. Sample groups are now ready-to-use groups, and the grouped reminder is now a grouped notification.
- The wording is unified: a failed answer is "Missed" everywhere, and "On failure" is now "When missed". Only "Reveal" shows the answer, and a card that leaves the queue "arrives".

### Fixed

- Lists under a title bar, such as a group or "Distill", now stop above the Android navigation bar. Before, they scrolled under its buttons.
- "Start distilling" now asks for notifications when they are not allowed. Before, a user who skipped that step during the welcome screens never received the cards of a distillation.
- In the French capitals, Israel answers "Jérusalem" instead of "nan", Vatican City is no longer written in English, and the capital of Kazakhstan is Astana instead of its former name.
- "Correct", "Again" and a typed answer now update the notification in place. Before, it closed and came back on top of the drawer to show the next review. In a chain, the next card is shown once and keeps the face it asks.

## [1.2.0] - 2026-12-07

### Added

- With "Do not disturb" on, the Schedule screen says when the reminder time falls inside it and at what time those reminders arrive.

### Changed

- New installs start with "Do not disturb" off, "Prioritize reviews" off on a new distillation, "After the last step" set to "Learned" in a new group instead of remanence, and notifications merged into one beyond 10 at the same moment instead of 5. "Cards per day" now brings that many cards a day unless "Prioritize reviews" is turned on. Settings already saved are kept.

### Fixed

- "Reveal", "Hide", "Correct", "Again", a typed answer and the next card of a chain no longer move the notification to the top of the drawer: it stays in its place among the others.
- Notifications of cards answered in the app, from a session opened by touching a notification, are now removed from the notification drawer. Before, only the touched one went away.
- Skipping the welcome screens no longer creates the sample group. It stays available from "New" in the Groups tab.
- With the asked side set to "Back", the group page and the card sheet now lead with the back and keep the front for the answer. "Random" still leads with the front.

## [1.1.1] - 2026-11-29

### Changed

- The app icon and the accent color of the light theme use a lighter blue, so the theme matches the icon.

## [1.0.0] - 2026-11-27

### Added

- Three tabs, Home, Groups and Settings, and a card creation button, in a flat light and dark theme.
- Text cards, each in a group, with an optional image from the gallery on each face. The card editor creates a group from its name. A new card waits in its group's queue until distillation brings it in.
- Bulk add from the "+" button: one card per line into a chosen or new group, with an editable separator (`;` by default) and a report of the skipped lines. The batch joins the end of the queue in order or shuffled.
- Presets: a sequence of reminder steps, from hours to years, and a failure behaviour: "Back to start", "One step back" or "Same step". Standard (1 day to 6 months) and Intensive (1 hour to 1 week) are shipped, and presets are created, duplicated, edited, deleted and made default from Settings. Every group follows one preset, and deleting a preset moves its groups to the default one with their progress.
- Groups tab: every group with its card count, due cards and distillation state, and a card search. "New" creates an empty group or a sample group, the capitals of the world in English or French.
- Group page: cards in progress (soonest first), waiting (in queue order, the next one marked) and learned (folded). Waiting cards are dragged to a new place, sent to the head or the end of the queue, or shuffled. "Hide the back" shows the fronts alone.
- Group settings: name, asked side (front, back or random, with a single progression per card), typed answer, and deletion of the group with its cards.
- Distillation: a group lets in its waiting cards a few a day from the head of its queue, even with the app closed. With "Prioritize reviews" (on by default), each card due for review that day takes the place of a new card. A missed day is not caught up.
- "Distill" screen of a group: sets the pace, pauses and resumes it, and estimates the day of the last arrival. It also edits, swaps or replaces the group's preset, and sets what follows the last step: a review every 3 months, 6 months (default) or year, or learned for good.
- Review sessions: the answer is revealed on tap, Correct and Again show the next due date, and the end screen offers a bonus round on the missed cards. "Review all" on a group page reviews every card but the learned ones; only today's due cards count.
- Card sheet: front, back, next date, last answers and "Review now". The step track puts the card at any step, with the date each one gives, or back in the queue. Lists show each card's next date, or "waiting".
- Typed answer, per group, in sessions and notifications: the answer is accepted despite case, accents, spaces and one typo, and the verdict comes with the expected answer.
- Card notifications at the reminder time, answered with Again, Reveal or Correct without opening the app. The answer leaves a short summary such as "Correct, next in 3 d". Touching a notification opens a session on its card or its group.
- Grouped reminder, as an alternative notification mode: one notification per group with its count of due cards, opening a session or chaining the cards inside the notification. A busy moment can also be merged into a single notification.
- Schedule: a fixed time (12:00 by default) or a time range over which the day's notifications are spread, and quiet hours (22:00 to 08:00 by default).
- A card reviewed in the app is not notified twice, and an ignored or swiped notification comes back the next day.
- Reminders survive a phone restart, and one missed while the phone was off arrives when it is back on. Settings shows refused notification and exact alarm permissions, with a way to allow them.
- "Smooth due dates" (off by default): a review due in 15 days or more moves by up to 3 days to the least busy day around it.
- Global pause from Settings: no notification and no new card until the resume, and due dates move forward one day per day of pause. Cards can still be reviewed in the app.
- Home tab: the agenda of today, late cards included, and the next six days, with the number of cards due within a month and within a year. Pulling the page down shows the number of cards notified so far.
- Export and import of all the data, images included, in a single zip file. Importing replaces the current data after a confirmation, and an invalid file changes nothing.
- Welcome screens on first launch: the principle of the app, distillation, a test notification, the permission requests and a sample group of the 197 capitals of the world. "Test notification" stays available in Settings.
- English and French throughout, notifications included. Language and theme follow the phone or are set in Settings.
- App icon following the phone's icon shape and themed icons, and shown in the status bar.
- "About" in Settings: a link to the GitHub repository and the version of the app.