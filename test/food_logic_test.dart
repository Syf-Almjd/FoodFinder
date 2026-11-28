import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:foodfinder/src/data/Remote/RemoteHttpRequest.dart';
import 'package:foodfinder/src/domain/models/FoodModel.dart';
import 'package:foodfinder/src/domain/shopping_list.dart';

const _sample = '''
{"meals":[{"idMeal":"1","strMeal":"Test Dish","strCategory":"Beef","strArea":"Italian",
"strIngredient1":"Rice","strMeasure1":"1 cup","strIngredient2":"Salt","strMeasure2":"1 tsp",
"strIngredient9":"Basil","strMeasure9":"3 leaves","strIngredient20":"Lime","strMeasure20":"1",
"strIngredient10":"","strMeasure10":" ","strIngredient11":null,"strMeasure11":null}]}
''';

void main() {
  test('search URL is https, host is correct and the term is encoded', () {
    final u = HttpRequestPage.buildUri('search.php', {'s': 'mac & cheese'});
    expect(u.scheme, 'https');
    expect(u.host, 'www.themealdb.com');
    expect(u.path, '/api/json/v1/1/search.php');
    expect(u.queryParameters['s'], 'mac & cheese');
    expect(u.toString(), contains('%26'));
    expect(Uri.parse(u.toString()).queryParameters['s'], 'mac & cheese');
  });

  test('all ingredient slots up to 20 are read, empty ones skipped', () {
    final meal = foodModelFromJson(_sample).meals!.first;
    final names = meal.ingredients.map((e) => e.name).toList();
    expect(names, ['Rice', 'Salt', 'Basil', 'Lime']);
    expect(meal.ingredients[2].measure, '3 leaves');
  });

  test('saved favourite JSON keeps ingredients 7 to 20 after a round trip', () {
    final meal = foodModelFromJson(_sample).meals!.first;
    final saved = jsonEncode(meal.toJson());
    final back = Meal.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    expect(back.ingredients.length, 4);
    expect(back.strMeal, 'Test Dish');
  });

  test('shopping list adds, skips duplicates, toggles, removes and clears', () {
    final meal = foodModelFromJson(_sample).meals!.first;
    var list = ShoppingList.addMeal([], meal.strMeal!, meal.ingredients);
    expect(list.length, 4);
    list = ShoppingList.addMeal(list, meal.strMeal!, meal.ingredients);
    expect(list.length, 4);
    list = ShoppingList.toggle(list, 1);
    expect(list[1].done, true);
    list = ShoppingList.clearDone(list);
    expect(list.map((e) => e.name), ['Rice', 'Basil', 'Lime']);
    list = ShoppingList.removeAt(list, 0);
    expect(list.first.name, 'Basil');
    expect(ShoppingList.removeAt(list, 99).length, list.length);
  });

  test('shopping list survives encode and decode, bad rows are skipped', () {
    final meal = foodModelFromJson(_sample).meals!.first;
    final list = ShoppingList.addMeal([], meal.strMeal!, meal.ingredients);
    final raw = ShoppingList.encode(list)..add('not json');
    final back = ShoppingList.decode(raw);
    expect(back.length, 4);
    expect(back.first.measure, '1 cup');
    expect(ShoppingList.decode(null), isEmpty);
  });
}
