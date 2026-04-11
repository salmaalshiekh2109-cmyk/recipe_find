import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';

enum RecipeStatus { initial, loading, loaded, error }

class RecipeProvider extends ChangeNotifier {
  final _api = ApiService();

  List<Recipe> _recipes = [];
  List<Recipe> _searchResults = [];
  RecipeStatus _status = RecipeStatus.initial;
  String _errorMessage = '';
  bool _isSearching = false;

  List<Recipe> get recipes => List.unmodifiable(_recipes);
  List<Recipe> get searchResults => List.unmodifiable(_searchResults);
  RecipeStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get isSearching => _isSearching;

  Future<void> loadRecipes() async {
    if (_status == RecipeStatus.loading) return;
    _status = RecipeStatus.loading;
    notifyListeners();

    try {
      _recipes = await _api.getRandomRecipes();
      _status = RecipeStatus.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _status = RecipeStatus.error;
    }
    notifyListeners();
  }

  Future<void> searchRecipes(String query) async {
    if (query.isEmpty) {
      clearSearch();
      return;
    }
    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _api.searchRecipes(query);
    } catch (_) {
      _searchResults = [];
    }
    notifyListeners();
  }

  void clearSearch() {
    _isSearching = false;
    _searchResults = [];
    notifyListeners();
  }
}
