import 'image_cache.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/utils/managers/app_constants.dart';
import '../../domain/models/FoodModel.dart';
import '../../domain/shopping_list.dart';

/// Saved meals. Stored on the device with the full meal JSON, so they open offline.
/// Uses the same keys as the earlier version, so existing favourites keep working.
class FavStore {
  static final ValueNotifier<List<Meal>> meals = ValueNotifier<List<Meal>>([]);

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final names = p.getStringList(AppConstants.favListNum) ?? <String>[];
      final out = <Meal>[];
      for (final n in names) {
        final s = p.getString(n);
        if (s == null) continue;
        try {
          out.add(Meal.fromJson(jsonDecode(s) as Map<String, dynamic>));
        } catch (_) {}
      }
      meals.value = out;
    } catch (_) {}
  }

  static bool isFav(Meal m) => meals.value.any((e) => e.strMeal == m.strMeal);

  static Future<void> toggle(Meal m) async {
    final name = m.strMeal ?? '';
    if (name.isEmpty) return;
    try {
      final p = await SharedPreferences.getInstance();
      final names =
          List<String>.from(p.getStringList(AppConstants.favListNum) ?? []);
      if (names.contains(name)) {
        names.remove(name);
        await p.remove(name);
      } else {
        names.add(name);
        await p.setString(name, jsonEncode(m.toJson()));
        MealImageCache.keep(m.strMealThumb);
      }
      await p.setStringList(AppConstants.favListNum, names);
    } catch (_) {}
    await load();
  }
}

/// The shopping list, kept on the device.
class ShoppingStore {
  static final ValueNotifier<List<ShoppingItem>> items =
      ValueNotifier<List<ShoppingItem>>([]);

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      items.value = ShoppingList.decode(p.getStringList(ShoppingList.prefsKey));
    } catch (_) {}
  }

  static Future<void> _set(List<ShoppingItem> l) async {
    items.value = l;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList(ShoppingList.prefsKey, ShoppingList.encode(l));
    } catch (_) {}
  }

  /// Returns how many new lines were added.
  static Future<int> addMeal(Meal m) async {
    final before = items.value.length;
    final next =
        ShoppingList.addMeal(items.value, m.strMeal ?? 'Meal', m.ingredients);
    await _set(next);
    return next.length - before;
  }

  static Future<void> toggle(ShoppingItem it) async {
    final i = items.value.indexWhere((e) => e.key == it.key);
    await _set(ShoppingList.toggle(items.value, i));
  }

  static Future<void> remove(ShoppingItem it) async {
    final i = items.value.indexWhere((e) => e.key == it.key);
    await _set(ShoppingList.removeAt(items.value, i));
  }

  static Future<void> clearDone() async =>
      _set(ShoppingList.clearDone(items.value));
}
