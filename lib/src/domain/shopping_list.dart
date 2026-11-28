import 'dart:convert';

import 'models/FoodModel.dart';

/// One line on the shopping list.
class ShoppingItem {
  final String name;
  final String measure;
  final String meal;
  final bool done;

  const ShoppingItem(
      {required this.name,
      required this.measure,
      required this.meal,
      this.done = false});

  ShoppingItem copyWith({bool? done}) => ShoppingItem(
      name: name, measure: measure, meal: meal, done: done ?? this.done);

  Map<String, dynamic> toJson() =>
      {'name': name, 'measure': measure, 'meal': meal, 'done': done};

  factory ShoppingItem.fromJson(Map<String, dynamic> j) => ShoppingItem(
      name: (j['name'] ?? '').toString(),
      measure: (j['measure'] ?? '').toString(),
      meal: (j['meal'] ?? '').toString(),
      done: j['done'] == true);

  String get key => '${name.toLowerCase()}|${meal.toLowerCase()}';
}

/// Pure list logic, kept free of Flutter so it can be unit tested.
class ShoppingList {
  /// SharedPreferences key.
  static const String prefsKey = 'shoppingList';

  /// Adds every ingredient of [meal]. The same ingredient from the same meal is not added twice.
  static List<ShoppingItem> addMeal(
      List<ShoppingItem> current, String mealName, List<MealIngredient> ing) {
    final out = List<ShoppingItem>.from(current);
    final seen = out.map((e) => e.key).toSet();
    for (final i in ing) {
      final item = ShoppingItem(name: i.name, measure: i.measure, meal: mealName);
      if (seen.add(item.key)) out.add(item);
    }
    return out;
  }

  static List<ShoppingItem> toggle(List<ShoppingItem> current, int index) {
    if (index < 0 || index >= current.length) return current;
    final out = List<ShoppingItem>.from(current);
    out[index] = out[index].copyWith(done: !out[index].done);
    return out;
  }

  static List<ShoppingItem> removeAt(List<ShoppingItem> current, int index) {
    if (index < 0 || index >= current.length) return current;
    return List<ShoppingItem>.from(current)..removeAt(index);
  }

  static List<ShoppingItem> clearDone(List<ShoppingItem> current) =>
      current.where((e) => !e.done).toList();

  static List<String> encode(List<ShoppingItem> items) =>
      items.map((e) => jsonEncode(e.toJson())).toList();

  /// Skips entries that cannot be read instead of failing.
  static List<ShoppingItem> decode(List<String>? raw) {
    final out = <ShoppingItem>[];
    for (final s in raw ?? const <String>[]) {
      try {
        out.add(ShoppingItem.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } catch (_) {}
    }
    return out;
  }
}
