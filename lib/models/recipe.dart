class Ingredient {
  final int id;
  final String name;
  final double amount;
  final String unit;
  final String original;

  const Ingredient({
    required this.id,
    required this.name,
    required this.amount,
    required this.unit,
    required this.original,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    amount: (json['amount'] as num?)?.toDouble() ?? 0,
    unit: json['unit'] as String? ?? '',
    original: json['original'] as String? ?? json['name'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'amount': amount,
    'unit': unit,
    'original': original,
  };
}

class NutritionInfo {
  final double calories;
  final double fat;
  final double carbs;
  final double protein;

  const NutritionInfo({
    required this.calories,
    required this.fat,
    required this.carbs,
    required this.protein,
  });

  factory NutritionInfo.fromJson(Map<String, dynamic> json) {
    final nutrients = json['nutrients'] as List<dynamic>? ?? [];

    double get(String name) {
      final n = nutrients.firstWhere(
        (e) => (e['name'] as String).toLowerCase() == name.toLowerCase(),
        orElse: () => <String, dynamic>{'amount': 0.0},
      );
      return (n['amount'] as num?)?.toDouble() ?? 0;
    }

    return NutritionInfo(
      calories: get('calories'),
      fat: get('fat'),
      carbs: get('carbohydrates'),
      protein: get('protein'),
    );
  }

  Map<String, dynamic> toJson() => {
    'nutrients': [
      {'name': 'Calories', 'amount': calories},
      {'name': 'Fat', 'amount': fat},
      {'name': 'Carbohydrates', 'amount': carbs},
      {'name': 'Protein', 'amount': protein},
    ],
  };
}

class Recipe {
  final int id;
  final String title;
  final String image;
  final int readyInMinutes;
  final int servings;
  final String summary;
  final List<Ingredient> ingredients;
  final List<String> instructions;
  final NutritionInfo? nutrition;

  const Recipe({
    required this.id,
    required this.title,
    required this.image,
    required this.readyInMinutes,
    required this.servings,
    required this.summary,
    required this.ingredients,
    required this.instructions,
    this.nutrition,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    // Ingredients
    final raw = json['extendedIngredients'] as List<dynamic>? ?? [];
    final ingredients = raw
        .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
        .toList();

    // Instructions
    final analyzed = json['analyzedInstructions'] as List<dynamic>? ?? [];
    final steps = analyzed.isNotEmpty
        ? (analyzed[0]['steps'] as List<dynamic>? ?? [])
        : <dynamic>[];
    final instructions = steps
        .map((s) => (s['step'] as String?)?.trim() ?? '')
        .toList();

    // Nutrition
    NutritionInfo? nutrition;
    if (json['nutrition'] != null) {
      nutrition = NutritionInfo.fromJson(
        json['nutrition'] as Map<String, dynamic>,
      );
    }

    // Strip HTML from summary
    final rawSummary = json['summary'] as String? ?? '';
    final summary = rawSummary.replaceAll(RegExp(r'<[^>]*>'), '');

    return Recipe(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      image: json['image'] as String? ?? '',
      readyInMinutes: json['readyInMinutes'] as int? ?? 0,
      servings: json['servings'] as int? ?? 2,
      summary: summary,
      ingredients: ingredients,
      instructions: instructions,
      nutrition: nutrition,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'image': image,
    'readyInMinutes': readyInMinutes,
    'servings': servings,
    'summary': summary,
    'extendedIngredients': ingredients.map((e) => e.toJson()).toList(),
    'analyzedInstructions': [
      {
        'steps': instructions
            .asMap()
            .entries
            .map((e) => {'number': e.key + 1, 'step': e.value})
            .toList(),
      },
    ],
    if (nutrition != null) 'nutrition': nutrition!.toJson(),
  };
}
