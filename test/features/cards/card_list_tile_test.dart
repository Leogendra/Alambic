import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/data/data_providers.dart';
import 'package:alambic/domain/cards/card_state.dart';
import 'package:alambic/domain/scheduling/due_policy.dart';
import 'package:alambic/domain/scheduling/scheduling_calendar.dart';
import 'package:alambic/domain/cards/flashcard.dart';
import 'package:alambic/features/cards/card_image.dart';
import 'package:alambic/features/cards/card_list_tile.dart';
import 'package:alambic/features/cards/card_status_formatter.dart';

import '../../support/screen_harness.dart';
import '../../support/test_images.dart';

void main() {
  Flashcard card({
    String? frontText,
    String? frontImagePath,
    String? backText,
    String? backImagePath,
  }) => Flashcard(
    id: 1,
    groupId: 1,
    frontText: frontText,
    frontImagePath: frontImagePath,
    backText: backText,
    backImagePath: backImagePath,
    createdAt: DateTime(2026, 11, 1),
    state: CardState.pending,
    step: null,
    dueAt: null,
    lastReviewedAt: null,
    notifiedAt: null,
    remindAt: null,
    queuePosition: 0,
  );

  Future<void> pumpTile(WidgetTester tester, Flashcard card) => pumpScreen(
    tester,
    Scaffold(
      body: CardListTile(
        card: card,
        formatter: CardStatusFormatter(
          strings: l10n,
          duePolicy: const DuePolicy(SchedulingCalendar()),
          calendar: const SchedulingCalendar(),
          now: DateTime(2026, 11, 10, 12),
        ),
        onTap: () {},
        showStanding: false,
      ),
    ),
    overrides: [imageStoreProvider.overrideWithValue(openTestImageStore())],
  );

  testWidgets('a face without text leaves its line out, no "Image" text', (
    tester,
  ) async {
    await pumpTile(
      tester,
      card(frontImagePath: 'flag.png', backText: 'Kabul'),
    );
    expect(find.byType(CardImage), findsOneWidget);
    expect(find.text('Kabul'), findsOneWidget);
    expect(find.text('Image'), findsNothing);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('an image on the back alone leaves the second line out', (
    tester,
  ) async {
    await pumpTile(
      tester,
      card(frontText: 'Kabul', backImagePath: 'flag.png'),
    );
    expect(find.text('Kabul'), findsOneWidget);
    expect(find.text('Image'), findsNothing);
    expect(find.byType(Text), findsOneWidget);
  });
}
