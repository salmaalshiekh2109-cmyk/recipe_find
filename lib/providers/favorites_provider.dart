import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe.dart';

class FavoritesProvider extends ChangeNotifier {
  static const _prefsKey = 'favorites_v1';
  List<Recipe> _favorites = [];

  List<Recipe> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(int id) => _favorites.any((r) => r.id == id);

  FavoritesProvider() {
    _load();
  }

  void toggleFavorite(Recipe recipe) {
    final idx = _favorites.indexWhere((r) => r.id == recipe.id);
    if (idx >= 0) {
      _favorites.removeAt(idx);
    } else {
      _favorites.add(recipe);
    }
    notifyListeners();
    _save();
  }

  // ── Persistence ────────────────────────────────────────────────────────────

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _favorites = list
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
      jsonEncode(_favorites.map((r) => r.toJson()).toList()),
    );
  }
}
