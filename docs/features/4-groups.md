# Feature 4 — Groups

Status: in progress (2026-12-13)

## Goal

Sort cards into flat [groups](../lexicon.md#group), find a card by search, see at a glance what is due in each group, distill a group, review it all, and set a group's name, [asked sides](../lexicon.md#asked-sides) and [typed answer](../lexicon.md#typed-answer). Its review schedule and end of sequence are set from its distillation ([Feature 8](8-distillation.md#screens)).

## Implementation overview

Every card is in a group: a group is created from the Groups tab, or on the fly from the card editor and the bulk add ([Feature 3](3-cards.md)).

### Groups tab

The tab shows a search field, then the groups in alphabetical order, one row each in a single panel. Each row gives the name and the number of cards, followed by "distillation" once the group's distillation is activated ("48 cards · distillation"), and a badge with the number of [due](../lexicon.md#due) cards when there are any. While its distillation is paused, the row is greyed and reads "Paused" instead ("64 cards · Paused"), with a pause icon when no card is due. "New", under the last group, opens a dialog with three kinds of group:

- "Empty group" asks for a name, then creates the group.
- "Ready-to-use group", with "Browse by theme", opens the "Ready-to-use groups" page: the [ready-to-use themes](../lexicon.md#ready-to-use-theme) in the language of the cards of the user's choice. Touching one opens the choice of its variant, then creates the [ready-to-use group](../lexicon.md#ready-to-use-group) and opens its page in place of "Ready-to-use groups", or opens the group already bearing its name ([Feature 11](11-ready-groups.md#choosing-a-ready-to-use-group)).
- "Import groups", with "From Alambic, Anki or another app.", opens "Import from", which says what can be imported and from which apps ([Feature 14](14-import-other-apps.md#saying-what-can-be-imported)). Each of its lines picks a [group file](../lexicon.md#group-file), an [Anki package](../lexicon.md#anki-package) or a CSV file. A single group is created and its page opens ([Feature 12](12-group-files.md#import)); a file that holds several lets the user choose among them first, and a CSV file lets them choose its columns ([Feature 14](14-import-other-apps.md#implementation-overview)).

"New" gives way to the search results like the list. The search finds the cards whose front or back holds the typed text, whatever the case and the accents: "chisinau" finds "Chișinău", "Égypte" finds "egypte", "coeur" finds "cœur". It shows the first 100 cards found, in creation order.

As soon as some text is typed, the group list gives way to the cards whose front or back contains that text, case-insensitively, across all groups (at most 100 results). An "x" at the right end of the field, shown once it holds some text, clears it and brings the group list back.

### Group page

The page of a group is titled with its name; from top to bottom:

- the large "Distill" button while the group does not distill, with a line explaining it and a band of light gliding once across the button when the page opens (nothing when the system asks for no animation), then, once activated, the tracking of its distillation in its place ([Feature 8](8-distillation.md#screens));
- the "Hide the back" / "Show the back" button, with a line saying how cards are asked;
- the cards, in three sections, each under a small title with its number of cards ("In progress · 4"), left out when empty. A small "Review all" button sits at the right of the first title, shown while the group has cards in progress or waiting; on the waiting title, it sits before "Reorder". Each card shows where it stands ([Feature 3](3-cards.md#where-a-card-stands)):
  - "In progress · N": the introduced cards that have a due date, in their sequence or in [remanence](../lexicon.md#remanence), soonest due first;
  - "Waiting · N": the [queue](../lexicon.md#queue), in its order, which the user can change ([Reordering the queue](#reordering-the-queue)). The cards do not say "waiting", their section does; while the group distills, the head of the queue, the next card the distillation introduces, reads "next", in grey;
  - "Learned · N": the [acquired](../lexicon.md#acquired) cards, folded by default; touching its title unfolds or folds it.

The "+" button opens the two floating buttons of the app, "Add a card" and "Add several cards", both starting in the group ([Feature 0](0-foundation.md#implementation-overview)). The toolbar opens the group settings.

### Reordering the queue

The order of the "Waiting" section is the order in which the distillation introduces the cards ([Feature 8](8-distillation.md#queue)), and the user changes it in two ways:

- a long press on a waiting card lifts it, and dragging it drops it at another place; the page scrolls when the card nears its top or bottom edge. A plain touch still opens the card sheet, and a swipe still scrolls;
- "Reorder", a round button with the icon of two arrows at the right of the "Waiting · N" title, shown from two waiting cards, opens the reordering mode. The rows become compact, the front alone, each with two buttons, "To the head" and "To the end", off where the card already is, and a handle that drags the card at once. A touch on a row opens nothing. The title then offers "Shuffle the queue", which draws a new order at random after a confirmation, and "Done", which leaves the mode; "Review all" is not shown there, and nor is the "+" button, which would cover the last rows.

Each move is written at once; the list shows the new order before the database confirms it, and the "next" mark follows the new head. The card sheet moves a single card to the head or the end too ([Feature 3](3-cards.md#card-sheet)).

### Review all

"Review all" opens a session on every card of the group, introduced or not. The cards due today come first, oldest due date first, and count normally; then the other introduced cards, soonest due first; then the pending cards in queue order. These last two kinds are [bonus reviews](../lexicon.md#bonus-review): their step and due date do not move, and a pending card stays pending. [Acquired](../lexicon.md#acquired) cards are left out.

The session is also a pre-test of the [queue](../lexicon.md#queue): a pending card answered "Again" (missed) goes to the head of the queue, and will be the next card the distillation introduces; "Correct" leaves it in place. Each missed card goes to the very top in turn, so the last one missed arrives first, ahead of the other missed ones and of the rest of the queue, unchanged. The move is made at each answer: leaving the session halfway keeps the cards already raised. The history records these answers as bonus reviews, without the move. "Review the missed cards now", at the end of the session, raises nothing.

### Asked sides

The asked sides of a group decide which face each display of its cards asks (session, notification, typed answer): "Front", the default; "Back", answered with the front; or "Random", the front or the back, one chance in two, drawn again at every display. The progression of the card is the same whichever face is asked. The option is set in the group settings.

The card lists of the group page and the [card sheet](3-cards.md#card-sheet) follow it too, since they have no display to draw for: they lead with the back when the group asks the back, and with the front otherwise, "Random" included. The other face comes second.

### Hiding the backs

The group page has a "Hide the back" button, which becomes "Show the back" once pressed (`CardGroup.backHidden`, stored with the group). While the backs are hidden, the card lists of the group page show the leading face of each card alone, the front unless the group [asks the back](#asked-sides), in which case the second line that goes away is the front. Nothing else changes: the card sheet, the search results, sessions and notifications are unchanged, and the stored cards are untouched.

### Sequence end and typed answer

A group carries two more options:

- After the last step, set from the "Distill" screen ([Feature 8](8-distillation.md#screens)): [acquired](../lexicon.md#acquired) (the default, "Learned"), or [remanence](../lexicon.md#remanence) at an interval of 3 months, 6 months (the default once chosen) or 1 year. They belong to the group rather than to the review schedule, so that two groups can share a rhythm and end it differently. Their effect on the cards, including switching from one to the other, is in [Feature 1](1-scheduling.md#after-the-last-step).
- The [typed answer](../lexicon.md#typed-answer), set in its settings, off by default: the cards of the group whose answer face has text are answered by typing it, in the notification ([Feature 7](7-notifications.md#typed-answer)) as in a session ([Feature 5](5-session.md#typed-answer)), with the same comparison.

### Group settings

A group's settings are, from top to bottom: its name; its asked sides and its typed answer, in one panel; "Export the group" and "Share the group", in one panel ([Feature 12](12-group-files.md#export)); its deletion. The asked sides take three segments, "Front", "Back" and "Random", under their title and at full width, since three segments do not fit beside it; a line under them says they are the face shown in sessions and notifications. The typed answer is a switch. They hold neither the review schedule nor the end of sequence: both are set from the "Distill" screen, next to the estimate they change ([Feature 8](8-distillation.md#screens)). A group has no pause of its own: only its distillation is paused ([Feature 8](8-distillation.md#pause)).

Deleting a group asks for confirmation, announcing how many cards go with it, then deletes the group with its cards, their history and its distillation.

### Counts and sections

The due count of the tab is computed by `GroupOverview` from all cards, the review schedule catalog and the current moment; it also marks the groups that have a distillation. The current moment is republished every minute (`currentMomentProvider`), so a card planned for 12:00 joins the count on time without any data change.

The sections of a group page are split by `GroupSections` from the cards of the group; the waiting one takes the queue order of the distillation (`DistillationQueue.inOrder`), so the page and the distillation cannot disagree on which card is next.

## Acceptance criteria

- [x] The tab lists the groups, one row each, with number of cards, "distillation" when it is activated, and number of due cards; no review schedule.
- [x] Search finds cards by their front or back, whatever the case and the accents, in both directions.
- [x] The search field shows an "x" at its right end once it holds text; touching it empties the field and brings the group list back.
- [x] A group page shows its cards in three sections with their counts, "In progress", "Waiting" and "Learned", each card with where it stands; its header recalls neither the number of cards nor the review schedule.
- [x] "In progress" is sorted soonest due first; "Waiting" follows the queue, and, while the group distills, its head reads "next"; no waiting card reads "waiting".
- [x] The learned section is folded by default; an empty section is absent.
- [x] A long press on a waiting card drags it to another place in the queue, written at once; a touch still opens the card sheet, and "next" follows the new head.
- [x] "Reorder" turns the waiting rows compact, with a handle and "To the head" and "To the end", each off where the card already is, and takes the "+" button away; "Shuffle the queue" draws a new order once confirmed; "Done" leaves the mode. A queue of one card offers no "Reorder".
- [x] On the waiting title, "Review all" and "Reorder" sit side by side without overlapping, down to a small phone.
- [x] A group that does not distill shows a large "Distill" button; once activated, its tracking replaces it. A band of light glides once across the button on arrival.
- [x] "Review all" asks the due cards first, then the other introduced cards, then the pending ones, all but the due ones as bonus reviews, and leaves acquired cards out.
- [x] In "Review all", a pending card answered "Again" goes to the head of the queue at once, the last one missed first.
- [x] The asked sides are chosen from the group settings: front, back or random.
- [x] The group page lists lead with the back when the group asks the back, with the front when it asks the front or at random; "Hide the back" then leaves the leading face alone.
- [x] "Hide the back" on a group page hides the second line of every card of its lists, and "Show the back" brings it back; the card sheet, the search and the sessions are unchanged.
- [x] A group is created, renamed, changes review schedule; a new group follows the global review schedule of the moment.
- [x] "New" creates an empty group named by the user, offers the ready-to-use groups ([Feature 11](11-ready-groups.md)), or imports groups from a file ([Feature 12](12-group-files.md), [Feature 14](14-import-other-apps.md)).
- [x] Deleting a group deletes its cards and their history.
- [x] A group whose distillation is paused is shown as such in the tab.
- [x] A new group is learned after the last step, with a remanence of 6 months ready to choose, and without typed answer.
- [x] The group settings set the typed answer; they show neither the review schedule nor the end of sequence.

## Test strategy

- The split into sections is tested as pure logic: the order of each section, cards in remanence, the head of the queue as next card.
- Counts are tested on an in-memory database filled through the services, at chosen moments: before and after the [daily slot](../lexicon.md#daily-slot).
- The order of "Review all" is tested as pure logic (due, introduced, pending, acquired), then on the group page, down to the session it opens.
- Raising a missed pending card is tested on an in-memory database with the queue as the distillation reads it: one card, several, a correct answer, a forced bonus, a card added afterwards, the next introduction; and through a session left after one answer.
- The group service is tested for creation, renaming, rejection of an empty name, the asked sides, the hiding of the backs, the end of sequence (the cards past their last step, switched in both directions) and deletion with its cards.
- The search is tested as pure logic: case and accents in both directions, ligatures, a card with one face only, the creation order and the limit of 100. A screen test checks that typing one more letter keeps the results on screen, without a frame of "No card found".
- The tab (list with a distilled group, with a paused distillation, and search), the group page and its settings are covered by screen tests with a capture on a sample data set, with a fixed clock; the group page (all three sections) and its settings in light and dark theme. The section titles and the "next" mark are checked on the page, and the acquired section is unfolded and folded again by touch. The queue is driven by touch, read back from the database each time: a long press dragged to the head, the head and end buttons of the reordering mode (captured in light and dark theme), a shuffle cancelled then confirmed with a seeded random generator, the "next" mark after each move, and the place of the title buttons on a group without card in progress. The settings screen is driven to change the asked sides and the typed answer, read back from the database. The leading face of the page is checked for each asked side. "New" is driven on the tab, read back from the database: the choices offered (captured) and an empty group named; its ready-to-use groups are tested with [Feature 11](11-ready-groups.md#test-strategy), and its import and the export rows of the settings with [Feature 12](12-group-files.md#test-strategy).

## File mapping

- `lib/application/groups/` — group service, creation of the ready-to-use groups, counts (`GroupOverview`), sections of a group page (`GroupSections`) and providers.
- `lib/application/reviews/whole_group_review.dart` — the order of "Review all".
- `lib/application/time/minute_ticker.dart` — current moment republished every minute.
- `lib/data/repositories/group_repository.dart` — group storage.
- `lib/features/groups/` — tab with its "New" dialog, group page, back button and group settings.
- `lib/features/groups/queue_section.dart` — the reorderable "Waiting" section and its reordering mode.
- `lib/domain/cards/card_search_index.dart` — the card search, whatever the case and the accents.
- `lib/features/cards/card_list_tile.dart` — card row shared by the group page and the search; its texts come from `card_status_formatter.dart`.

## Technical details

Search folds the texts in Dart (`FoldedText.fold`, shared with the typed answer and the order of the ready-to-use groups) rather than with SQLite `LIKE`, which ignores the case of ASCII letters only. The folding covers Latin-1, Latin Extended-A, the Romanian "ș" and "ț", and drops combining accents.

The search reads the cards already held by `allCardsProvider` and makes no query of its own. `CardSearchIndex` folds every card once, when the cards change (`cardSearchIndexProvider`); a typed letter then only compares folded texts, under a millisecond for 20,000 cards where folding them all takes some 60 ms. `cardSearchProvider` is synchronous: a query per typed text, as a `StreamProvider.family`, would start each new text in a loading state and show "No card found" for a frame between two letters. Both providers are `autoDispose`: a family that is not keeps one instance per text typed since the app started.

The group page is a single `CustomScrollView`: the waiting section is a `SliverReorderableList` inside it, so a dragged card scrolls the whole page. A list nested in a non-scrolling `ListView` would not scroll at all while dragging. Until the database answers, the section keeps the order of the last move by card id, and drops it as soon as the order it receives changes.

Cards due at the same moment keep their creation order in "Review all": Dart's sort is not stable, so the order breaks ties on the card id.
