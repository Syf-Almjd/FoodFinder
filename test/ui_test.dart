import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodfinder/src/data/local/image_cache.dart';
import 'package:foodfinder/src/config/themes/pal.dart';
import 'package:foodfinder/src/config/themes/theme_manager.dart';
import 'package:foodfinder/src/data/local/stores.dart';
import 'package:foodfinder/src/domain/models/FoodModel.dart';
import 'package:foodfinder/src/domain/shopping_list.dart';
import 'package:foodfinder/src/presentation/Modules/Home/detailsPage.dart';
import 'package:foodfinder/src/presentation/Modules/Shopping/shopping_page.dart';
import 'package:foodfinder/src/presentation/Shared/ad_banner.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _meal = '''
{"meals":[{"idMeal":"1","strMeal":"Test Dish","strCategory":"Beef","strArea":"Italian",
"strInstructions":"Boil the rice. Add salt. Serve warm.",
"strIngredient1":"Rice","strMeasure1":"1 cup","strIngredient2":"Salt","strMeasure2":"1 tsp",
"strIngredient3":"Basil","strMeasure3":"3 leaves"}]}
''';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AdBanner.enabled = false;
    MealImageCache.enabled = false;
    ShoppingStore.items.value = [];
    FavStore.meals.value = [];
  });

  test('text colours reach WCAG AA (4.5:1) in light and dark', () {
    for (final p in [Pal.light, Pal.dark]) {
      expect(contrastRatio(p.text, p.bg), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(p.muted, p.bg), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(p.muted, p.card), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(p.accent, p.card), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(p.onAccent, p.accent), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('shopping list header count matches the rows, and tapping a row updates it',
      (t) async {
    ShoppingStore.items.value = const [
      ShoppingItem(name: 'Rice', measure: '1 cup', meal: 'A', done: true),
      ShoppingItem(name: 'Salt', measure: '1 tsp', meal: 'A'),
      ShoppingItem(name: 'Lime', measure: '1', meal: 'B'),
    ];
    await t.pumpWidget(MaterialApp(
        theme: getApplicationTheme(),
        home: const Scaffold(body: ShoppingPage())));
    expect(find.text('2 of 3 left'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    expect(find.text('Salt'), findsOneWidget);
    expect(find.text('Lime'), findsOneWidget);
    expect(find.text('Clear checked items'), findsOneWidget);
    await t.tap(find.text('Salt'));
    await t.pump();
    expect(find.text('1 of 3 left'), findsOneWidget);
  });

  testWidgets('empty shopping list shows the empty state', (t) async {
    await t.pumpWidget(MaterialApp(
        theme: getDarkApplicationTheme(),
        home: const Scaffold(body: ShoppingPage())));
    expect(find.text('Your list is empty'), findsOneWidget);
    expect(find.text('0 of 0 left'), findsOneWidget);
  });

  testWidgets('details page lists all ingredients and adds them to the list',
      (t) async {
    final meal = foodModelFromJson(_meal).meals!.first;
    await t.pumpWidget(
        MaterialApp(theme: getApplicationTheme(), home: DetailsPage(meal)));
    expect(find.text('Test Dish'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    expect(find.text('3 leaves'), findsOneWidget);
    expect(find.text('Boil the rice. Add salt. Serve warm.'), findsOneWidget);
    await t.tap(find.text('Add all to list'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(ShoppingStore.items.value.length, 3);
  });
}
