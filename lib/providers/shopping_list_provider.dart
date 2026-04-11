import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe.dart';
import '../models/shopping_item.dart';

class ShoppingListProvider extends ChangeNotifier {
  static const _prefsKey = 'shopping_list_v1';
  List<ShoppingItem> _items = [];

  List<ShoppingItem> get items => List.unmodifiable(_items);
  int get pendingCount => _items.where((i) => !i.isChecked).length;

  ShoppingListProvider() {
    _load();
  }

  bool hasIngredientsFromRecipe(int recipeId) =>
      _items.any((i) => i.recipeId == recipeId);

  void addIngredientsFromRecipe(Recipe recipe) {
    for (final ing in recipe.ingredients) {
      final idx = _items.indexWhere(
        (i) => i.name.toLowerCase() == ing.name.toLowerCase(),
      );
      if (idx >= 0) {
        // Accumulate amounts for duplicate ingredients
        _items[idx] = _items[idx].copyWith(
          amount: _items[idx].amount + ing.amount,
          unit: _items[idx].unit.isNotEmpty ? _items[idx].unit : ing.unit,
        );
      } else {
        _items.add(
          ShoppingItem(
            id: '${recipe.id}_${ing.id}_${DateTime.now().millisecondsSinceEpoch}',
            name: ing.name,
            amount: ing.amount,
            unit: ing.unit,
            recipeId: recipe.id,
            recipeName: recipe.title,
          ),
        );
      }
    }
    notifyListeners();
    _save();
  }

  void addCustomItem(String name, double amount, String unit) {
    _items.add(
      ShoppingItem(
        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        amount: amount,
        unit: unit.trim(),
        recipeId: 0,
        recipeName: 'My Items',
      ),
    );
    notifyListeners();
    _save();
  }

  void toggleItem(String id) {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(isChecked: !_items[idx].isChecked);
      notifyListeners();
      _save();
    }
  }

  void removeItem(String id) {
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
    _save();
  }

  void clearChecked() {
    _items.removeWhere((i) => i.isChecked);
    notifyListeners();
    _save();
  }

  void clearAll() {
    _items.clear();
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
        _items = list
            .map((e) => ShoppingItem.fromJson(e as Map<String, dynamic>))
            .toList();
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode(_items.map((i) => i.toJson()).toList()),
    );
  }
}
