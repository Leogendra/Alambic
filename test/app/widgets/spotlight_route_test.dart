import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:alambic/app/theme/alambic_theme.dart';
import 'package:alambic/app/widgets/spotlight_route.dart';

void main() {
  const message = 'Tap here';
  late GlobalKey target;

  setUp(() => target = GlobalKey());

  /// A button-sized box in the middle of the screen, to point out.
  Future<void> pumpHost(
    WidgetTester tester, {
    bool disableAnimations = false,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AlambicTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Scaffold(
          body: Center(child: SizedBox(key: target, width: 100, height: 40)),
        ),
      ),
    ),
  );

  Future<bool> spotlight(WidgetTester tester) => showSpotlight(
    tester.element(find.byKey(target)),
    target: target,
    message: message,
  );

  double messageOpacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.text(message),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  Future<void> touchTarget(WidgetTester tester) async {
    await tester.tapAt(tester.getCenter(find.byKey(target)));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the message after a pause, then rings until touched', (
    tester,
  ) async {
    await pumpHost(tester);
    final touched = spotlight(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(messageOpacity(tester), 0);
    await tester.pump(const Duration(seconds: 1));
    expect(messageOpacity(tester), 1);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    await touchTarget(tester);
    expect(await touched, isTrue);
    expect(find.text(message), findsNothing);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('touched elsewhere, it goes away with false', (tester) async {
    await pumpHost(tester);
    final touched = spotlight(tester);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(await touched, isFalse);
    expect(find.text(message), findsNothing);
  });

  testWidgets('only fades in when animations are disabled', (tester) async {
    await pumpHost(tester, disableAnimations: true);
    final touched = spotlight(tester);
    await tester.pumpAndSettle();
    expect(find.text(message), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);

    await touchTarget(tester);
    expect(await touched, isTrue);
  });
}
