// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodfinder/src/app.dart';
import 'package:foodfinder/src/domain/NaviController.dart';
import 'package:foodfinder/src/presentation/Cubits/theme_bloc/theme_bloc.dart';
import 'package:foodfinder/src/presentation/Cubits/theme_bloc/theme_event.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Renders the real app shell (MyApp -> NavigationController -> HomePage) with
/// mocked network data, in light and dark, at 2x. Set RENDER_PREFIX to write
/// PNGs, e.g. RENDER_PREFIX=/tmp/after flutter test test/home_render_test.dart

const _meals = [
  ['Penne Arrabiata', 'Vegetarian'],
  ['Pad Thai', 'Seafood'],
  ['Shakshuka', 'Vegetarian'],
  ['Beef Wellington', 'Beef'],
  ['Chicken Handi', 'Chicken'],
  ['Kumpir', 'Side'],
  ['Poutine', 'Miscellaneous'],
  ['Lasagne', 'Pasta'],
  ['Tamiya', 'Vegan'],
  ['Corba', 'Side'],
  ['Big Mac', 'Beef'],
  ['Apple Tart', 'Dessert'],
];

Map<String, dynamic> _meal(int i) {
  final m = _meals[i % _meals.length];
  return {
    'idMeal': '${52000 + i}',
    'strMeal': m[0],
    'strCategory': m[1],
    'strArea': 'Test',
    'strInstructions':
        'Heat the oil in a large pan over medium heat. Add the garlic and '
            'chilli and cook for one minute. Stir in the tomatoes and simmer '
            'for fifteen minutes, then season well. Toss with the pasta and '
            'serve straight away with fresh basil.',
    'strYoutube': 'https://www.youtube.com/watch?v=test',
    'strIngredient1': 'Penne',
    'strMeasure1': '1 pound',
    'strIngredient2': 'Olive oil',
    'strMeasure2': '1/4 cup',
    'strIngredient3': 'Garlic',
    'strMeasure3': '3 cloves',
    'strIngredient4': 'Tomatoes',
    'strMeasure4': '1 tin',
    'strIngredient5': 'Basil',
    'strMeasure5': '6 leaves',
    'strMealThumb': 'https://img.test/meal_${i % _meals.length}.png',
  };
}

int _counter = 0;

Future<http.Response> _handler(http.Request r) async {
  if (r.url.path.endsWith('random.php')) {
    return http.Response(
        jsonEncode({
          'meals': [_meal(_counter++)]
        }),
        200);
  }
  if (r.url.path.endsWith('search.php')) {
    final q = (r.url.queryParameters['s'] ?? '').toLowerCase();
    final hits = [
      for (var i = 0; i < _meals.length; i++)
        if (_meals[i][0].toLowerCase().contains(q)) _meal(i)
    ];
    return http.Response(jsonEncode({'meals': hits}), 200);
  }
  return http.Response('', 404);
}

Future<Uint8List> _photo(int seed) async {
  const size = 200.0;
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  final hue = (seed * 47.0) % 360;
  c.drawRect(
      const Rect.fromLTWH(0, 0, size, size),
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(size, size), [
          HSLColor.fromAHSL(1, hue, 0.45, 0.30).toColor(),
          HSLColor.fromAHSL(1, (hue + 30) % 360, 0.5, 0.18).toColor(),
        ]));
  c.drawCircle(
      const Offset(100, 100), 78, Paint()..color = const Color(0xFFF4F1EA));
  c.drawCircle(
      const Offset(100, 100),
      58,
      Paint()
        ..color = HSLColor.fromAHSL(1, (hue + 20) % 360, 0.6, 0.55).toColor());
  c.drawCircle(
      const Offset(80, 85),
      16,
      Paint()
        ..color = HSLColor.fromAHSL(1, (hue + 90) % 360, 0.5, 0.45).toColor());
  c.drawCircle(
      const Offset(122, 112),
      20,
      Paint()
        ..color = HSLColor.fromAHSL(1, (hue + 50) % 360, 0.7, 0.65).toColor());
  final img = await rec.endRecording().toImage(200, 200);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

class _FakeResponse extends Stream<List<int>> implements HttpClientResponse {
  _FakeResponse(this.bytes);
  final Uint8List bytes;
  @override
  int get statusCode => 200;
  @override
  int get contentLength => bytes.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  StreamSubscription<List<int>> listen(void Function(List<int>)? onData,
      {Function? onError, void Function()? onDone, bool? cancelOnError}) {
    return Stream<List<int>>.fromIterable([bytes]).listen(onData,
        onError: onError, onDone: onDone, cancelOnError: cancelOnError);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeRequest implements HttpClientRequest {
  _FakeRequest(this.uri, this.photos);
  @override
  final Uri uri;
  final Map<String, Uint8List> photos;
  @override
  final HttpHeaders headers = _FakeHeaders();
  @override
  Future<HttpClientResponse> close() async =>
      _FakeResponse(photos[uri.pathSegments.last] ?? Uint8List(0));
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeClient implements HttpClient {
  _FakeClient(this.photos);
  final Map<String, Uint8List> photos;
  @override
  bool autoUncompress = true;
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeRequest(url, photos);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<void> _loadFonts() async {
  ByteData bytes(String path) =>
      ByteData.sublistView(File(path).readAsBytesSync());
  for (final family in ['poppins', 'Roboto']) {
    final loader = FontLoader(family);
    for (final f in ['Poppins-Medium', 'Poppins-Bold']) {
      loader.addFont(Future.value(bytes('assets/fonts/$f.ttf')));
    }
    await loader.load();
  }
  final root = Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/flutter';
  final icons = FontLoader('MaterialIcons')
    ..addFont(Future.value(bytes(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')));
  await icons.load();
}

Future<void> _shot(WidgetTester tester, GlobalKey key, String name) async {
  final prefix = Platform.environment['RENDER_PREFIX'];
  if (prefix == null) return;
  await tester.runAsync(() async {
    final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    File('${prefix}_$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Map<String, Object> _savedFavourites() {
  final names = <String>[];
  final values = <String, Object>{};
  for (final i in [3, 7, 1]) {
    final m = _meal(i);
    names.add(m['strMeal'] as String);
    values[m['strMeal'] as String] = jsonEncode(m);
  }
  return {...values, 'FavListNum': names};
}

void main() {
  testWidgets('render home, favourites and details in light and dark at 2x',
      (tester) async {
    SharedPreferences.setMockInitialValues(_savedFavourites());
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/google_mobile_ads'),
        (call) async => null);
    await _loadFonts();
    final photos = <String, Uint8List>{};
    await tester.runAsync(() async {
      for (var i = 0; i < _meals.length; i++) {
        photos['meal_$i.png'] = await _photo(i);
      }
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final key = GlobalKey();

    Future<void> settle([int ms = 400]) async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(Duration(milliseconds: ms));
      }
      await tester.pump(const Duration(seconds: 2));
    }

    Future<void> pass(String theme) async {
      await _shot(tester, key, '${theme}_home');
      await tester.tap(find.text('Favorites'));
      await settle();
      await _shot(tester, key, '${theme}_favs');
      await tester.tap(find.text('Home'));
      await settle();
      await tester.tap(find.text('Penne Arrabiata').first);
      await settle();
      await _shot(tester, key, '${theme}_details');
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await settle();
    }

    await HttpOverrides.runZoned(() async {
      await http.runWithClient(() async {
        await tester.pumpWidget(RepaintBoundary(key: key, child: const MyApp()));
        await settle(100);
        await pass('light');

        final ctx = tester.element(find.byType(NavigationController));
        BlocProvider.of<ThemeBloc>(ctx)
            .add(ThemeEventChange(ThemeEventType.toggleDark));
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        await _shot(tester, key, 'mid_switch');
        await settle();
        await pass('dark');
      }, () => MockClient(_handler));
    }, createHttpClient: (c) => _FakeClient(photos));
  });
}
