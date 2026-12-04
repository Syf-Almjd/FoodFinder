import 'package:http/http.dart' as http;

import '../../domain/models/FoodModel.dart';

/// Thrown when the meal API cannot be reached or answers with an error.
class FoodApiException implements Exception {
  final String message;
  const FoodApiException(this.message);

  @override
  String toString() => message;
}

class HttpRequestPage {
  HttpRequestPage({http.Client? client}) : _client = client ?? http.Client();

  static const _host = 'www.themealdb.com';
  static const _base = '/api/json/v1/1';

  final http.Client _client;

  Future<FoodModel> _get(String path, [Map<String, String>? query]) async {
    final url = Uri.https(_host, '$_base/$path', query);
    try {
      final response =
          await _client.get(url).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw FoodApiException('Server answered ${response.statusCode}');
      }
      return foodModelFromJson(response.body);
    } on FoodApiException {
      rethrow;
    } catch (_) {
      throw const FoodApiException('Could not reach the server');
    }
  }

  /// One random dish (kept for callers that need a single meal).
  Future<FoodModel?> getFoodData() => _get('random.php');

  /// Fetches [count] distinct random dishes. Tops up a couple of times when
  /// the API returns duplicates. Throws only if nothing could be loaded.
  Future<List<Meal>> fetchRandomMeals({int count = 10}) async {
    final byId = <String, Meal>{};
    Object? lastError;
    for (var round = 0; round < 3 && byId.length < count; round++) {
      final missing = count - byId.length;
      final results = await Future.wait(
        List.generate(
          missing,
          (_) => _get('random.php').then<FoodModel?>((v) => v).catchError(
            (Object e) {
              lastError = e;
              return null;
            },
          ),
        ),
      );
      for (final model in results) {
        for (final meal in model?.meals ?? <Meal>[]) {
          final id = meal.idMeal;
          if (id != null) byId.putIfAbsent(id, () => meal);
        }
      }
    }
    if (byId.isEmpty && lastError != null) throw lastError!;
    return byId.values.take(count).toList();
  }

  /// All meals matching [query]; an empty list means no match.
  Future<List<Meal>> searchMeals(String query) async {
    final model = await _get('search.php', {'s': query});
    return model.meals ?? <Meal>[];
  }

  void close() => _client.close();
}
