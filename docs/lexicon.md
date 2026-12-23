# Lexicon — Alambic

The only place where terms are defined. Specs link here instead of redefining them. The name used in the code is given in parentheses, then the English interface word in quotes when it differs from the term. The French interface words live in `lib/l10n/app_fr.arb`, not here.

## Terms

### Card

A front / back flashcard (`Flashcard`). Each face holds plain text and/or an image. A card always belongs to one [group](#group) and has a single progression: its state, [step](#step), [due date](#due-date) and history. Its states are [pending](#pending), active (walking its sequence) and completed (past its last [step](#step)) (`CardState`). Whether a completed card comes back is not a state of the card: its group says it, through its [remanence](#remanence) or [acquired](#acquired) option.

### Pending

State of a card never introduced (`CardState.pending`; "waiting"). Every new card starts there, at the end of the [queue](#queue) of its group, with no due date. Only the [distillation](#distillation) of its group introduces it; resetting a card sends it back there.

### Queue

The pending cards of a group, in a fixed order that is the only one (`queuePosition`): the [distillation](#distillation) takes its head. A card created in the group, moved into it while pending, or put back in the queue, joins its end, and so does a bulk add, as a whole batch. A pending card missed in "Review all" goes to its head. The user can also reorder it by hand: a card dragged to another place or sent to the head or the end, or the whole queue shuffled.

### Distillation

A permanent setting of a group that introduces its [pending](#pending) cards a few at a time, "N cards a day" (`Distillation`). A group has at most one; it does not exist until the user activates it, and afterwards is only adjusted, paused or resumed. It never stops nor ends: a card added later joins the [queue](#queue) and arrives at the same pace.

### Asked side

The face shown as the question of a display (`CardSide`). The [asked sides](#asked-sides) of its group decide it: always the front, always the back, or one of the two drawn at random at every display. It changes nothing to the progression of the card.

### Asked sides

Option of a group (`CardGroup.askedSides`; "Asked side") that decides the [asked side](#asked-side) of each display of its cards: "Front" (the default), "Back", or "Random", the front or the back, one chance in two.

### Group

A flat list of cards sharing a [review schedule](#review-schedule) (`CardGroup`), with its [distillation](#distillation), its [asked sides](#asked-sides), its end of sequence ([remanence](#remanence) or [acquired](#acquired)) and its [typed answer](#typed-answer) option. Every card is in a group.

### Ready-to-use theme

A set of cards shipped with the app, such as the capitals (`ReadyGroupTheme`), described with the others in a catalog file (`ReadyGroupCatalog`). It can be split into parts, such as the continents, each written once per language, and its whole gathers every part. Whole or part, it is offered as a variant (`ReadyGroupPart`).

### Ready-to-use group

A group created from the cards of a [ready-to-use theme](#ready-to-use-theme) rather than typed by the user ("Ready-to-use group"; `ReadyGroupService`), from three choices: its theme, its variant and the language of its cards (`ReadyGroupEdition`). Once created, it is an ordinary group.

### Group file

A zip file that holds one [group](#group): its name and its cards in order, with their images, and nothing of their progression nor of its settings (`GroupFile`). It is how a group is given to someone else, saved or shared, and imported as a new group. The files of other apps are not group files.

### Anki package

A file that Anki or AnkiDroid exports: `.apkg` for some decks, `.colpkg` for the whole collection (`AnkiPackage`). Its layout is described in [Anki package](external/anki-package.md).

### Deck

A list of cards in Anki. Decks can be nested ("Lang::Spanish"). Each one that has cards of its own is imported as one [group](#group).

### Note

What an Anki user writes: a list of fields, such as a word and its translation (`AnkiNote`). Anki makes one card or more out of a note, through the templates of its note type (`AnkiNoteType`). Alambic has no such notion: only the cards are imported.

### Review schedule

The intervals between the reviews (`ReviewSchedule`): interval sequence and behaviour when missed. The interface says "Review schedule", or "Schedule" in short. It says nothing of when in the day nor how a card is notified: that is the [notification time](#notification-time) of the app. A group follows a whole review schedule, the global one at its creation; a card follows its group.

### Step

Position of a card in the sequence of its review schedule (`step`): the index of the interval currently waited. A card never answered has no step. The user can put a card at any step from its sheet (`StepTarget`): it is then scheduled as if an answer had brought it there.

### Remanence

End of sequence of a group (`AfterLastStep.remanence`): past the last [step](#step) of its review schedule, a card comes back forever at a fixed interval of the group (`RemanenceInterval`: 3 months, 6 months or 1 year), or at its last step when that is longer. It counts as one more step after the last one.

### Acquired

The other end of sequence of a group (`AfterLastStep.acquired`; "Learned"): past the last [step](#step), the card has no due date any more.

### Typed answer

Option of a group (`CardGroup.typedAnswer`): its cards whose answer face has text are answered by typing that text, compared leniently, instead of saying "Correct".

### Due date

Moment when a card becomes [due](#due) again (`dueAt`). For an interval of a day or more, it is the [daily slot](#daily-slot) on the target day; for a shorter interval, the answer moment plus the interval.

### Notification time

When the reviews are notified (`NotificationTimeSettings`; kind `NotificationTimeKind`, screen `NotificationTimeScreen`): a fixed time (12:00 by default) or a time range. One for the whole app, set in Settings with the notification mode (one notification per card, or one grouped notification per group).

### Daily slot

Time of day at which the due dates of a day or more fall (`NotificationTimeSettings.dailySlot`): the fixed time of the [notification time](#notification-time), or the start of its time range.

### Day

Scheduling day, which starts at 4am rather than midnight (`SchedulingCalendar`). Every "same day" and "today" rule uses it.

### Due

A card is due today when its due date has passed, or when it falls today and the card has not already been reviewed today (`DuePolicy`).

### Pause

A period during which a [distillation](#distillation) introduces no card. There are two kinds, and a group has no pause of its own:

- the pause of one distillation (`Distillation.pausedAt`), which stops nothing else: the notifications go on and no [due date](#due-date) moves;
- the global pause (`app_settings.paused_at`), which holds back every distillation and every notification, and moves every due date forward one day for each day it lasts, as if those days had not passed.

### Notification moment

Moment at which a scheduled card is notified (`DeliveryPlanner`). It is usually its [due date](#due-date), but a time range spreads the cards of a day over the range, and a [swipe reminder](#swipe-reminder) brings a swiped card back later the same day.

### Swipe reminder

The notification of a card that comes back after its notification was swiped away, once the delay set in Settings has passed (`flashcards.remind_at`). A swipe records no answer: it only puts the card off. Off by default, a swiped card then waits for the next day.

### Wake-up

A moment at which the app is woken up by an alarm to show what is due. Wake-ups are planned from the [notification moments](#notification-moment); the notifications themselves are built when the wake-up fires.

### Bonus review

An answer to a card that is not due, pending cards included. It is written to the history but changes neither the step nor the due date, and a pending card stays pending (missed in "Review all", it still goes to the head of its [queue](#queue)).
