import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:alambic/app/theme/alambic_theme.dart';
import 'package:alambic/l10n/generated/app_localizations.dart';

/// Phone-sized surface matching the mockup artboards (390 x 844).
const Size phoneSize = Size(390, 844);

/// A small Android phone (360 x 640 dp).
const Size smallPhoneSize = Size(360, 640);

/// The largest text size of the Android settings.
const double largeTextScale = 2;

/// The English texts, the language of the screens under test by default.
final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

/// Pumps [screen] inside the app theme and the localizations of [locale]
/// (English by default), at phone size. [amoledBlack] puts the dark theme on
/// its black page.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  Brightness brightness = Brightness.light,
  bool amoledBlack = false,
  Locale locale = const Locale('en'),
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = phoneSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: switch ((brightness, amoledBlack)) {
          (Brightness.light, _) => AlambicTheme.light(),
          (Brightness.dark, false) => AlambicTheme.dark(),
          (Brightness.dark, true) => AlambicTheme.black(),
        },
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Lays the current screen out again on a small phone, then with large text,
/// and back to the current layout: an overflow, or any other exception, fails
/// the test there.
Future<void> expectNoOverflow(WidgetTester tester) async {
  final size = tester.view.physicalSize;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view.physicalSize = smallPhoneSize;
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: 'on a $smallPhoneSize phone');
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = largeTextScale;
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: 'with text x$largeTextScale');
  tester.platformDispatcher.clearTextScaleFactorTestValue();
  await tester.pumpAndSettle();
}

/// Whether this run writes the screen captures: `--dart-define=shots=true`.
const bool writeShots = bool.fromEnvironment('shots');

/// The pixel ratio of the captures: `--dart-define=shotScale=3`. Above 1, they
/// go to `build/shots_x<scale>/` so as not to replace the ones of the docs.
const int shotScale = int.fromEnvironment('shotScale', defaultValue: 1);

/// Writes the image of the widget found by [finder] to `build/shots/[name].png`
/// when the run asks for it ([writeShots]), and does nothing otherwise. The
/// captures are for looking at the screens, not for comparing them: nothing
/// fails on a pixel.
Future<void> captureShot(
  WidgetTester tester,
  Finder finder,
  String name,
) async {
  if (!writeShots) return;
  var renderObject = tester.element(finder).renderObject!;
  while (!renderObject.isRepaintBoundary) {
    renderObject = renderObject.parent!;
  }
  final layer = renderObject.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(
      renderObject.paintBounds,
      pixelRatio: shotScale.toDouble(),
    );
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    image.dispose();
    final file = File(
      '${shotScale == 1 ? 'build/shots' : 'build/shots_x$shotScale'}/$name.png',
    );
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
}

/// Decodes the image file at [path] into the image cache. A widget test does
/// no real I/O outside [WidgetTester.runAsync]: an image shown before being
/// cached would never load.
Future<void> precacheImageFile(WidgetTester tester, String path) =>
    tester.runAsync(() async {
      final loaded = Completer<void>();
      final stream = FileImage(File(path)).resolve(ImageConfiguration.empty);
      final listener = ImageStreamListener(
        (image, synchronousCall) => loaded.complete(),
        onError: loaded.completeError,
      );
      stream.addListener(listener);
      await loaded.future;
      stream.removeListener(listener);
    });
