import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/data/database/alambic_database.dart';
import 'package:alambic/data/repositories/card_repository.dart';
import 'package:alambic/data/repositories/pause_repository.dart';
import 'package:alambic/domain/distillation/distillation_settings.dart';
import 'package:alambic/domain/reviews/review_outcome.dart';
import 'package:alambic/domain/reviews/review_source.dart';
import 'package:alambic/features/home/home_screen.dart';
import 'package:alambic/features/session/session_screen.dart';

import '../../support/fixed_clock.dart';
import '../../support/screen_harness.dart';
import '../../support/sample_data.dart';
import '../../support/test_database.dart';
import '../../support/test_screen.dart';

void main() {
  late AlambicDatabase database;
  final renderAt = DateTime(2026, 11, 10, 12, 30);

  setUp(() => database = openTestDatabase());
  tearDown(() => closeTestDatabase(database));

  /// Sample data answered in part at 12:05 and a "Japanese" group distilling
  /// one card a day.
  Future<void> seed(WidgetTester tester) async {
    await tester.runAsync(() async {
      final samples = SampleServices(database, FixedClock(sampleNow));
      final capitals = await seedSampleData(samples);
      final japanese = await samples.groups.create('Japanese');
      await samples.card('猫', 'cat', groupId: japanese);
      await samples.card('犬', 'dog', groupId: japanese);
      await samples.distillations.activate(
        japanese,
        const DistillationSettings(prioritizeReviews: true),
      );
      final cards = await CardRepository(database).getCardsOfGroup(capitals);
      samples.clock.now = DateTime(2026, 11, 10, 12, 5);
      for (final card in cards.take(2)) {
        await samples.reviews.answer(
          card.id,
          ReviewOutcome.correct,
          source: ReviewSource.notification,
        );
      }
    });
  }

  for (final (name, brightness, amoledBlack) in [
    ('light', Brightness.light, false),
    ('dark', Brightness.dark, false),
    ('black', Brightness.dark, true),
  ]) {
    testScreen('home in $name theme', (tester) async {
      await seed(tester);
      await pumpScreen(
        tester,
        const Scaffold(body: SafeArea(child: HomeScreen())),
        brightness: brightness,
        amoledBlack: amoledBlack,
        overrides: screenOverrides(database, renderAt),
      );
      expect(find.text('Japanese 1'), findsNWidgets(2));
      expect(find.text('Capitals 2'), findsOneWidget);
      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text(l10n.homeReview), findsOneWidget);
      // The global pause is started from Settings, not from Home.
      expect(find.byIcon(Icons.pause), findsNothing);
      await captureShot(tester, find.byType(HomeScreen), 'home_$name');
      await expectNoOverflow(tester);
    });
  }

  testScreen('home in French', (tester) async {
    await seed(tester);
    await pumpScreen(
      tester,
      const Scaffold(body: SafeArea(child: HomeScreen())),
      locale: const Locale('fr'),
      overrides: screenOverrides(database, renderAt),
    );
    expect(find.text("AUJOURD'HUI"), findsOneWidget);
    expect(find.text('Réviser'), findsOneWidget);
    await captureShot(tester, find.byType(HomeScreen), 'home_french');
    await expectNoOverflow(tester);
  });

  testScreen('home during the global pause', (tester) async {
    await seed(tester);
    await tester.runAsync(
      () =>
          PauseRepository(database)
              .startGlobalPause(sampleNow, shiftedDay: DateTime(2026, 11, 10)),
    );
    await pumpScreen(
      tester,
      const Scaffold(body: SafeArea(child: HomeScreen())),
      overrides: screenOverrides(database, renderAt),
    );
    expect(find.text('Resume'), findsOneWidget);
    // The cards stay reviewable from the app.
    expect(find.text(l10n.homeReview), findsOneWidget);
    await captureShot(tester, find.byType(HomeScreen), 'home_paused');
    await expectNoOverflow(tester);
  });

  group('"Review"', () {
    /// Peru and Laos due today at 12:00, Mitochondrion late since
    /// yesterday, and Mongolia answered at 12:05. Returns the ids of the
    /// cards by front.
    Future<Map<String, int>> seedDue(WidgetTester tester) async =>
        (await tester.runAsync(() async {
          final samples = SampleServices(database, FixedClock(sampleNow));
          final capitals = await samples.groups.create('Capitals');
          final biology = await samples.groups.create('Biology');
          final ids = {
            for (final (front, back) in [
              ('Mongolia', 'Ulaanbaatar'),
              ('Peru', 'Lima'),
              ('Laos', 'Vientiane'),
            ])
              front: await samples.card(front, back, groupId: capitals),
            'Mitochondrion': await samples.card(
              'Mitochondrion',
              'Powerhouse of the cell',
              groupId: biology,
            ),
          };
          samples.clock.now = DateTime(2026, 11, 9, 9);
          await samples.introduceAll(biology);
          samples.clock.now = sampleNow;
          await samples.introduceAll(capitals);
          samples.clock.now = DateTime(2026, 11, 10, 12, 5);
          await samples.reviews.answer(
            ids['Mongolia']!,
            ReviewOutcome.correct,
            source: ReviewSource.notification,
          );
          return ids;
        }))!;

    testScreen('opens a session on the due cards, earliest due first', (
      tester,
    ) async {
      final ids = await seedDue(tester);
      await pumpScreen(
        tester,
        const Scaffold(body: SafeArea(child: HomeScreen())),
        overrides: screenOverrides(database, renderAt),
      );
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.homeReview));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      final session = tester.widget<SessionScreen>(find.byType(SessionScreen));
      expect(session.isBonus, isFalse);
      expect(session.items.map((item) => item.cardId), [
        ids['Mitochondrion'],
        ids['Peru'],
        ids['Laos'],
      ]);
    });

    testScreen('is absent once no card is due', (tester) async {
      final ids = await seedDue(tester);
      await tester.runAsync(() async {
        final samples = SampleServices(
          database,
          FixedClock(DateTime(2026, 11, 10, 12, 10)),
        );
        for (final front in ['Peru', 'Laos', 'Mitochondrion']) {
          await samples.reviews.answer(
            ids[front]!,
            ReviewOutcome.correct,
            source: ReviewSource.notification,
          );
        }
      });
      await pumpScreen(
        tester,
        const Scaffold(body: SafeArea(child: HomeScreen())),
        overrides: screenOverrides(database, renderAt),
      );
      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text(l10n.homeReview), findsNothing);
    });
  });

  testScreen('the coming month and year, at the end of the timeline', (
    tester,
  ) async {
    await seed(tester);
    await tester.runAsync(() async {
      final samples = SampleServices(database, FixedClock(sampleNow));
      final vocabulary = await samples.groups.create('Vocabulary');
      for (var word = 1; word <= 40; word++) {
        await samples.card('word $word', 'meaning $word', groupId: vocabulary);
      }
      await samples.distillations.activate(
        vocabulary,
        const DistillationSettings(prioritizeReviews: true),
      );
    });
    await pumpScreen(
      tester,
      const Scaffold(body: SafeArea(child: HomeScreen())),
      overrides: screenOverrides(database, renderAt),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('8'), findsOneWidget);
    expect(find.text('cards within a month'), findsOneWidget);
    expect(find.text('28'), findsOneWidget);
    expect(find.text('cards within a year'), findsOneWidget);
    await captureShot(tester, find.byType(HomeScreen), 'home_coming');
    await expectNoOverflow(tester);
  });

  testScreen('pulling the timeline down uncovers the cards seen', (
    tester,
  ) async {
    await seed(tester);
    await pumpScreen(
      tester,
      const Scaffold(body: SafeArea(child: HomeScreen())),
      brightness: Brightness.dark,
      overrides: screenOverrides(database, renderAt),
    );
    expect(find.text('cards seen'), findsNothing);
    // From the title, which takes no touch: the drag wins at once, before
    // the move, instead of competing with the tap of a row.
    final pull = await tester.startGesture(
      tester.getCenter(find.text(l10n.homeTitle)),
    );
    await pull.moveBy(const Offset(0, 200));
    await tester.pump();
    expect(find.text('cards seen'), findsOneWidget);
    await captureShot(tester, find.byType(HomeScreen), 'home_seen');
    await pull.up();
    await tester.pumpAndSettle();
    expect(find.text('cards seen'), findsNothing);
  });
}
