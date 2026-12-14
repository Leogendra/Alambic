import 'package:flutter_riverpod/misc.dart';
import 'package:alambic/application/about/about_providers.dart';
import 'package:alambic/application/cards/card_draft.dart';
import 'package:alambic/application/cards/card_service.dart';
import 'package:alambic/application/clock.dart';
import 'package:alambic/application/distillation/distillation_service.dart';
import 'package:alambic/application/groups/group_service.dart';
import 'package:alambic/application/groups/ready_group_providers.dart';
import 'package:alambic/application/reviews/review_service.dart';
import 'package:alambic/application/scheduling/ignored_schedule_changes.dart';
import 'package:alambic/application/time/minute_ticker.dart';
import 'package:alambic/data/data_providers.dart';
import 'package:alambic/data/about/app_about.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/images/image_store.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/distillation_repository.dart';
import 'package:alambic/data/repositories/group_repository.dart';
import 'package:alambic/data/repositories/notification_settings_repository.dart';
import 'package:alambic/data/repositories/pause_repository.dart';
import 'package:alambic/data/repositories/review_schedule_repository.dart';
import 'package:alambic/data/repositories/review_repository.dart';
import 'package:alambic/domain/scheduling/due_policy.dart';
import 'package:alambic/domain/scheduling/review_scheduler.dart';
import 'package:alambic/domain/scheduling/scheduling_calendar.dart';

import 'fake_app_about.dart';
import 'fixed_clock.dart';
import 'test_images.dart';
import 'test_ready_group_catalog.dart';

/// Moment at which sample data is created and screens are rendered:
/// Tuesday 10 November 2026, 9am.
final DateTime sampleNow = DateTime(2026, 11, 10, 9);

/// Services over [database], driven by [clock].
class SampleServices {
  factory SampleServices(
    AlambicDatabase database,
    FixedClock clock, {
    ImageStore? images,
  }) => SampleServices._(
    database,
    clock,
    images ?? openTestImageStore(),
    DistillationService(
      distillations: DistillationRepository(database),
      cards: CardRepository(database),
      settings: NotificationSettingsRepository(database),
      pauses: PauseRepository(database),
      scheduler: const ReviewScheduler(SchedulingCalendar()),
      calendar: const SchedulingCalendar(),
      clock: clock.call,
      scheduleChangeListener: const IgnoredScheduleChanges(),
    ),
  );

  SampleServices._(this.database, this.clock, this.images, this.distillations)
    : cards = CardService(
        cards: CardRepository(database),
        reviewSchedules: ReviewScheduleRepository(database),
        settings: NotificationSettingsRepository(database),
        images: images,
        scheduler: const ReviewScheduler(SchedulingCalendar()),
        clock: clock.call,
        scheduleChangeListener: const IgnoredScheduleChanges(),
      ),
      groups = GroupService(
        groups: GroupRepository(database),
        cards: CardRepository(database),
        reviewSchedules: ReviewScheduleRepository(database),
        settings: NotificationSettingsRepository(database),
        images: images,
        scheduler: const ReviewScheduler(SchedulingCalendar()),
        clock: clock.call,
        scheduleChangeListener: const IgnoredScheduleChanges(),
      ),
      reviews = ReviewService(
        cards: CardRepository(database),
        reviewSchedules: ReviewScheduleRepository(database),
        settings: NotificationSettingsRepository(database),
        reviews: ReviewRepository(database),
        scheduler: const ReviewScheduler(SchedulingCalendar()),
        duePolicy: const DuePolicy(SchedulingCalendar()),
        clock: clock.call,
        scheduleChangeListener: const IgnoredScheduleChanges(),
      );

  final AlambicDatabase database;
  final FixedClock clock;
  final ImageStore images;
  final DistillationService distillations;
  final CardService cards;
  final GroupService groups;
  final ReviewService reviews;

  /// A new card of [groupId], pending in its queue.
  Future<int> card(String front, String back, {required int groupId}) => cards
      .create(CardDraft(frontText: front, backText: back, groupId: groupId));

  /// Introduces every pending card of [groupId] now, as a distillation would
  /// have done earlier: each becomes due today at the daily slot. Lets a
  /// test start from introduced cards without running distillations.
  Future<void> introduceAll(int groupId) async {
    final repository = CardRepository(database);
    final timeSettings = await NotificationSettingsRepository(database)
        .loadNotificationTimeSettings();
    for (final card in await repository.getCardsOfGroup(groupId)) {
      if (card.isPending) {
        await repository.applySchedule(
          card.id,
          const ReviewScheduler(SchedulingCalendar())
              .introduction(dailySlot: timeSettings.dailySlot, now: clock()),
        );
      }
    }
  }
}

/// A "Capitals" group of four cards, a "Spanish" group of two and a
/// "Biology" group of one, all introduced. Returns the id of "Capitals".
Future<int> seedSampleData(SampleServices services) async {
  final capitals = await services.groups.create('Capitals');
  final spanish = await services.groups.create('Spanish');
  final biology = await services.groups.create('Biology');
  await services.card('Mongolia', 'Ulaanbaatar', groupId: capitals);
  await services.card('Peru', 'Lima', groupId: capitals);
  await services.card('Laos', 'Vientiane', groupId: capitals);
  await services.card('Myanmar', 'Naypyidaw', groupId: capitals);
  await services.card('eat', 'comer', groupId: spanish);
  await services.card('drink', 'beber', groupId: spanish);
  await services.card(
    'Mitochondrion',
    'Powerhouse of the cell',
    groupId: biology,
  );
  for (final groupId in [capitals, spanish, biology]) {
    await services.introduceAll(groupId);
  }
  return capitals;
}

/// Overrides rendering screens over [database] at the fixed moment [now].
List<Override> screenOverrides(
  AlambicDatabase database,
  DateTime now, {
  ImageStore? images,
  AppAbout? about,
}) => [
  databaseProvider.overrideWithValue(database),
  imageStoreProvider.overrideWithValue(images ?? openTestImageStore()),
  clockProvider.overrideWithValue(() => now),
  currentMomentProvider.overrideWith((ref) => Stream.value(now)),
  appAboutProvider.overrideWithValue(about ?? FakeAppAbout()),
  readyGroupCatalogProvider.overrideWithValue(testReadyGroupCatalog),
];
