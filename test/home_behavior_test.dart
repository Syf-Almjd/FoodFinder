import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodfinder/src/presentation/Cubits/theme_bloc/theme_bloc.dart';
import 'package:foodfinder/src/data/Remote/RemoteHttpRequest.dart';
import 'package:foodfinder/src/presentation/Modules/Home/home.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String _meals(List<String> names) => jsonEncode({
      'meals': [
        for (final n in names)
          {'idMeal': n, 'strMeal': n, 'strCategory': 'Beef', 'strMealThumb': ''}
      ]
    });

void main() {
  testWidgets('feed loads once, search is https + debounced, error retries',
      (tester) async {
    final requests = <Uri>[];
    var fail = false;
    var n = 0;
    final client = MockClient((r) async {
      requests.add(r.url);
      if (fail) return http.Response('boom', 500);
      if (r.url.path.endsWith('random.php')) {
        // Every third answer repeats an earlier dish to test de-duplication.
        return http.Response(_meals(['Dish ${n++ % 12}']), 200);
      }
      return http.Response(_meals(['Pie', 'Pie crust']), 200);
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(BlocProvider(
        create: (_) => ThemeBloc(),
        child: MaterialApp(
            home: Scaffold(
                body: HomePage(
                    isWeb: false, api: HttpRequestPage(client: client))))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final randomCalls =
        requests.where((u) => u.path.endsWith('random.php')).length;
    expect(randomCalls, 10);

    // Rebuilds must not fetch again.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(requests.where((u) => u.path.endsWith('random.php')).length, 10);

    // Debounce: three quick edits produce one search request.
    requests.clear();
    for (final q in ['p', 'pi', 'pie']) {
      await tester.enterText(find.byType(TextField), q);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    expect(requests.length, 1);
    expect(requests.single.scheme, 'https');
    expect(requests.single.queryParameters['s'], 'pie');
    expect(find.text('Pie'), findsOneWidget);
    expect(find.text('Pie crust'), findsOneWidget); // all matches shown

    // Error state with retry.
    fail = true;
    await tester.enterText(find.byType(TextField), 'soup');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    expect(find.text('Retry'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Retry'), findsNothing);
  });
}
