import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe.dart';

class RecentlyViewedProvider extends ChangeNotifier {
  static const _prefsKey = 'recently_viewed_v1';
  static const _maxCount = 10;

  List<Recipe> _recipes = [];

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  RecentlyViewedProvider() {
    _load();
  }

  void addRecipe(Recipe recipe) {
    _recipes.removeWhere((r) => r.id == recipe.id);
    _recipes.insert(0, recipe);
    if (_recipes.length > _maxCount) {
      _recipes = _recipes.take(_maxCount).toList();
    }
    notifyListeners();
    _save();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _recipes = list
            .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
            .toList();
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode(_recipes.map((r) => r.toJson()).toList()),
    );
  }
}
