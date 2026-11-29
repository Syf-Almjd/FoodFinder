import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:foodfinder/src/data/local/image_cache.dart';
import 'package:foodfinder/src/domain/NaviController.dart';
import 'package:foodfinder/src/presentation/Cubits/theme_bloc/theme_bloc.dart';
import 'package:foodfinder/src/config/themes/pal.dart';
import 'package:foodfinder/src/presentation/Modules/Theme/theme_reveal.dart';
import 'package:foodfinder/src/presentation/Shared/ad_banner.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Color> _px(WidgetTester t, int x, int y) async {
  final b = ThemeReveal.boundaryKey.currentContext!.findRenderObject()
      as RenderRepaintBoundary;
  final c = await t.runAsync(() async {
    final img = await b.toImage(pixelRatio: t.view.devicePixelRatio);
    final d = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    final i = (y * img.width + x) * 4;
    final v = d!.buffer.asUint8List();
    return Color.fromARGB(255, v[i], v[i + 1], v[i + 2]);
  });
  return c!;
}

bool _near(Color a, Color b) =>
    (a.red - b.red).abs() < 6 &&
    (a.green - b.green).abs() < 6 &&
    (a.blue - b.blue).abs() < 6;

void main() {
  testWidgets('theme switch grows a circle from the toggle: near the toggle the new theme shows first, the far corner later',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    AdBanner.enabled = false;
    MealImageCache.enabled = false;
    // Same wiring as MyApp without AdaptiveTheme, which needs a platform plugin in tests.
    await t.pumpWidget(BlocProvider(
      create: (_) => ThemeBloc(),
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) => MaterialApp(
          theme: state.themeData,
          themeAnimationDuration: Duration.zero,
          builder: (context, child) => RepaintBoundary(
              key: ThemeReveal.boundaryKey, child: child ?? const SizedBox()),
          home: const NavigationController(),
        ),
      ),
    ));
    await t.pump(const Duration(milliseconds: 300));
    final size = t.view.physicalSize / t.view.devicePixelRatio;
    final near = Offset(size.width - 6, 140);
    final far = Offset(6, size.height - 4);
    final dpr = t.view.devicePixelRatio;
    int px(double v) => (v * dpr).round();

    // Before: light everywhere.
    expect(_near(await _px(t, px(near.dx), px(near.dy)), Pal.light.bg), true);

    await t.tap(find.bySemanticsLabel('Switch to dark theme'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 260));
    final midNear = await _px(t, px(near.dx), px(near.dy));
    final midFar = await _px(t, px(far.dx), px(far.dy));
    // Mid transition: the point near the toggle is already dark, the far corner is still light.
    expect(_near(midNear, Pal.dark.bg), true, reason: 'near $midNear');
    expect(_near(midFar, Pal.light.bg), true, reason: 'far $midFar');

    await t.pump(const Duration(milliseconds: 900));
    await t.pump(const Duration(milliseconds: 100));
    expect(_near(await _px(t, px(far.dx), px(far.dy)), Pal.dark.bg), true);
  });
}
