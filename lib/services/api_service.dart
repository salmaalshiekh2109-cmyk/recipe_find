import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/recipe.dart';
import 'sample_recipes.dart';

class ApiService {
  static const _base = 'https://api.spoonacular.com';

  bool get _isDemoMode =>
      kSpoonacularApiKey.isEmpty || kSpoonacularApiKey == 'YOUR_API_KEY_HERE';

  // ── Public API ─────────────────────────────────────────────────────────────

  Future<List<Recipe>> getRandomRecipes({int number = 12}) async {
    if (_isDemoMode) return List.from(sampleRecipes);
    try {
      final uri = Uri.parse(
        '$_base/recipes/random?number=$number&apiKey=$kSpoonacularApiKey',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return (data['recipes'] as List<dynamic>)
            .map((r) => Recipe.fromJson(r as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return List.from(sampleRecipes);
  }

  Future<List<Recipe>> searchRecipes(String query, {int number = 12}) async {
    if (_isDemoMode) {
      final q = query.toLowerCase();
      return sampleRecipes
          .where((r) => r.title.toLowerCase().contains(q))
          .toList();
    }
    try {
      final uri = Uri.parse('$_base/recipes/complexSearch').replace(
        queryParameters: {
          'query': query,
          'number': number.toString(),
          'apiKey': kSpoonacularApiKey,
          'addRecipeInformation': 'true',
          'fillIngredients': 'true',
          'addRecipeNutrition': 'true',
        },
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        return (data['results'] as List<dynamic>)
            .map((r) => Recipe.fromJson(r as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    final q = query.toLowerCase();
    return sampleRecipes
        .where((r) => r.title.toLowerCase().contains(q))
        .toList();
  }

  Future<Recipe?> getRecipeDetails(int id) async {
    if (_isDemoMode) {
      try {
        return sampleRecipes.firstWhere((r) => r.id == id);
      } catch (_) {
        return null;
      }
    }
    try {
      final uri = Uri.parse(
        '$_base/recipes/$id/information?apiKey=$kSpoonacularApiKey&includeNutrition=true',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        return Recipe.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
      }
    } catch (_) {}
    return null;
  }
}
