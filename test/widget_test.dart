import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:recipe_finder/main.dart';
import 'package:recipe_finder/models/recipe.dart';
import 'package:recipe_finder/models/shopping_item.dart';
import 'package:recipe_finder/providers/favorites_provider.dart';
import 'package:recipe_finder/providers/shopping_list_provider.dart';
import 'package:recipe_finder/providers/recipe_provider.dart';
import 'package:recipe_finder/widgets/recipe_card.dart';

// ── Helpers ───────────────────────────────────────────────────────────────────

const _stubRecipe = Recipe(
  id: 42,
  title: 'Test Pasta',
  image: '',
  readyInMinutes: 30,
  servings: 4,
  summary: 'A simple test recipe.',
  ingredients: [
    Ingredient(
      id: 1,
      name: 'pasta',
      amount: 200,
      unit: 'g',
      original: '200g pasta',
    ),
    Ingredient(
      id: 2,
      name: 'salt',
      amount: 1,
      unit: 'tsp',
      original: '1 tsp salt',
    ),
  ],
  instructions: ['Boil water.', 'Cook pasta.', 'Drain and serve.'],
  nutrition: NutritionInfo(calories: 350, fat: 4, carbs: 68, protein: 12),
);

/// Wraps [child] in the three providers used by the app.
Widget _withProviders(Widget child) => MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => RecipeProvider()),
    ChangeNotifierProvider(create: (_) => FavoritesProvider()),
    ChangeNotifierProvider(create: (_) => ShoppingListProvider()),
  ],
  child: MaterialApp(home: child),
);

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  // ── App smoke test ──────────────────────────────────────────────────────────
  testWidgets('App launches and shows bottom navigation bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecipeFinderApp());
    await tester.pump(); // first frame

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('Favourites'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
  });

  // ── RecipeCard ──────────────────────────────────────────────────────────────
  testWidgets('RecipeCard renders title and meta', (WidgetTester tester) async {
    await tester.pumpWidget(
      _withProviders(RecipeCard(recipe: _stubRecipe, onTap: () {})),
    );

    expect(find.text('Test Pasta'), findsOneWidget);
    expect(find.text('30 min'), findsOneWidget);
    expect(find.text('4 servings'), findsOneWidget);
  });

  testWidgets('RecipeCard calls onTap when tapped', (
    WidgetTester tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      _withProviders(
        RecipeCard(recipe: _stubRecipe, onTap: () => tapped = true),
      ),
    );

    await tester.tap(find.byType(GestureDetector).first);
    expect(tapped, isTrue);
  });

  // ── FavoritesProvider ───────────────────────────────────────────────────────
  test('FavoritesProvider: toggleFavorite adds then removes a recipe', () {
    final provider = FavoritesProvider();

    expect(provider.isFavorite(_stubRecipe.id), isFalse);

    provider.toggleFavorite(_stubRecipe);
    expect(provider.isFavorite(_stubRecipe.id), isTrue);
    expect(provider.favorites.length, 1);

    provider.toggleFavorite(_stubRecipe);
    expect(provider.isFavorite(_stubRecipe.id), isFalse);
    expect(provider.favorites.length, 0);
  });

  // ── ShoppingListProvider ────────────────────────────────────────────────────
  test(
    'ShoppingListProvider: addIngredientsFromRecipe adds all ingredients',
    () {
      final provider = ShoppingListProvider();

      provider.addIngredientsFromRecipe(_stubRecipe);

      expect(provider.items.length, _stubRecipe.ingredients.length);
      expect(provider.pendingCount, _stubRecipe.ingredients.length);
      expect(provider.hasIngredientsFromRecipe(_stubRecipe.id), isTrue);
    },
  );

  test('ShoppingListProvider: toggleItem marks item as checked', () {
    final provider = ShoppingListProvider();
    provider.addIngredientsFromRecipe(_stubRecipe);

    final itemId = provider.items.first.id;
    expect(provider.items.first.isChecked, isFalse);

    provider.toggleItem(itemId);
    expect(provider.items.first.isChecked, isTrue);
    expect(provider.pendingCount, _stubRecipe.ingredients.length - 1);
  });

  test('ShoppingListProvider: clearChecked removes only checked items', () {
    final provider = ShoppingListProvider();
    provider.addIngredientsFromRecipe(_stubRecipe);

    provider.toggleItem(provider.items.first.id);
    provider.clearChecked();

    expect(provider.items.length, _stubRecipe.ingredients.length - 1);
  });

  test('ShoppingListProvider: removeItem removes the correct item', () {
    final provider = ShoppingListProvider();
    provider.addIngredientsFromRecipe(_stubRecipe);

    final idToRemove = provider.items.first.id;
    provider.removeItem(idToRemove);

    expect(provider.items.any((i) => i.id == idToRemove), isFalse);
  });

  test('ShoppingListProvider: duplicate ingredients accumulate amounts', () {
    final provider = ShoppingListProvider();
    provider.addIngredientsFromRecipe(_stubRecipe);
    provider.addIngredientsFromRecipe(_stubRecipe); // add same recipe again

    final pasta = provider.items.firstWhere((i) => i.name == 'pasta');
    expect(pasta.amount, 400); // 200 + 200
  });

  test('ShoppingListProvider: clearAll empties the list', () {
    final provider = ShoppingListProvider();
    provider.addIngredientsFromRecipe(_stubRecipe);
    provider.clearAll();

    expect(provider.items, isEmpty);
  });

  // ── ShoppingItem model ──────────────────────────────────────────────────────
  test('ShoppingItem.copyWith preserves unmodified fields', () {
    const item = ShoppingItem(
      id: 'x1',
      name: 'onion',
      amount: 2,
      unit: 'pcs',
      recipeId: 1,
      recipeName: 'Soup',
    );

    final updated = item.copyWith(isChecked: true, amount: 5);

    expect(updated.id, 'x1');
    expect(updated.name, 'onion');
    expect(updated.amount, 5.0);
    expect(updated.isChecked, isTrue);
    expect(updated.recipeName, 'Soup');
  });
}
