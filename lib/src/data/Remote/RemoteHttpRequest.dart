import 'package:http/http.dart' as http;

import '../../domain/models/FoodModel.dart';

class HttpRequestPage {
  static const String host = 'www.themealdb.com';

  /// Builds a TheMealDB v1 URL. Always https, and the query is encoded.
  static Uri buildUri(String endpoint, [Map<String, String>? query]) =>
      Uri.https(host, '/api/json/v1/1/$endpoint', query);

  Future<FoodModel?> _get(Uri url) async {
    try {
      final response =
          await http.get(url).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        return foodModelFromJson(response.body);
      }
    } catch (_) {
      // Offline or a bad response: the caller treats null as "no data".
    }
    return null;
  }

  Future<FoodModel?> getFoodData() => _get(buildUri('random.php'));

  Future<FoodModel?> searchFoodData(String foodname) {
    final term = foodname.trim();
    if (term.isEmpty) return getFoodData();
    return _get(buildUri('search.php', {'s': term}));
  }
}
