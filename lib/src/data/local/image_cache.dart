import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Disk cache for meal photos so saved meals keep their picture offline.
/// Long-lived on purpose: a saved meal should not lose its photo after a month.
class MealImageCache {
  /// Tests switch this off so no plugin call is made.
  static bool enabled = true;

  static final CacheManager manager = CacheManager(Config('mealImages',
      stalePeriod: const Duration(days: 365), maxNrOfCacheObjects: 1000));

  /// Makes sure the photo is on disk (downloads it only when it is not cached yet).
  static Future<void> keep(String? url) async {
    if (!enabled || url == null || url.isEmpty) return;
    try {
      await manager.getSingleFile(url);
    } catch (_) {}
  }
}
