import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../models/recipe.dart';
import '../providers/favorites_provider.dart';
import '../providers/recently_viewed_provider.dart';
import '../providers/shopping_list_provider.dart';

// ═════════════════════════════════════════════════════════════════════════════
// Recipe Detail Screen
// ═════════════════════════════════════════════════════════════════════════════

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final String? heroTag;

  const RecipeDetailScreen({super.key, required this.recipe, this.heroTag});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<RecentlyViewedProvider>().addRecipe(widget.recipe);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final heroTag = widget.heroTag;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            // ── Hero image app bar ───────────────────────────────────────
            SliverAppBar(
              expandedHeight: 320,
              pinned: true,
              stretch: true,
              backgroundColor: kPrimaryColor,
              foregroundColor: Colors.white,
              title: Text(
                recipe.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                // Favourite toggle
                Consumer<FavoritesProvider>(
                  builder: (ctx, favs, _) {
                    final isFav = favs.isFavorite(recipe.id);
                    return IconButton(
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(isFav),
                          color: isFav ? Colors.redAccent : Colors.white,
                        ),
                      ),
                      onPressed: () {
                        favs.toggleFavorite(recipe);
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: Text(
                              isFav
                                  ? 'Removed from favourites'
                                  : 'Added to favourites',
                            ),
                            backgroundColor: kPrimaryColor,
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                // Shopping cart
                Consumer<ShoppingListProvider>(
                  builder: (ctx, list, _) {
                    final has = list.hasIngredientsFromRecipe(recipe.id);
                    return IconButton(
                      icon: Icon(
                        has ? Icons.shopping_cart : Icons.add_shopping_cart,
                        color: has ? kAccentColor : Colors.white,
                      ),
                      tooltip: 'Add all to shopping list',
                      onPressed: () {
                        list.addIngredientsFromRecipe(recipe);
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: const Text(
                              'Ingredients added to shopping list',
                            ),
                            backgroundColor: kAccentColor,
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(width: 4),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Hero image
                    Hero(
                      tag: heroTag ?? 'recipe_image_${recipe.id}',
                      child: CachedNetworkImage(
                        imageUrl: recipe.image,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => Container(
                          color: kSecondaryColor.withValues(alpha: 0.25),
                        ),
                        errorWidget: (_, _, _) => Container(
                          color: kSecondaryColor.withValues(alpha: 0.25),
                          child: const Icon(
                            Icons.restaurant,
                            color: Colors.white,
                            size: 64,
                          ),
                        ),
                      ),
                    ),
                    // Deep gradient so title is readable
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xCC000000)],
                          stops: [0.4, 1.0],
                        ),
                      ),
                    ),
                    // Recipe title anchored to bottom of image
                    Positioned(
                      left: 16,
                      right: 80,
                      bottom: 16,
                      child: Text(
                        recipe.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                          shadows: [
                            Shadow(blurRadius: 12, color: Color(0xCC000000)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // ── Pinned white tab bar ─────────────────────────────────────
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                TabBar(
                  indicatorColor: kPrimaryColor,
                  indicatorWeight: 3,
                  labelColor: kPrimaryColor,
                  unselectedLabelColor: kTextColor,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                  ),
                  tabs: const [
                    Tab(text: 'Ingredients'),
                    Tab(text: 'Instructions'),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _IngredientsTab(recipe: recipe),
              _InstructionsTab(recipe: recipe),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Pinned tab bar delegate ───────────────────────────────────────────────────

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => Material(
    color: Colors.white,
    elevation: overlapsContent ? 3 : 0,
    shadowColor: Colors.black26,
    child: tabBar,
  );

  @override
  bool shouldRebuild(covariant _TabBarDelegate old) => false;
}

// ── Ingredients tab ───────────────────────────────────────────────────────────

class _IngredientsTab extends StatefulWidget {
  final Recipe recipe;
  const _IngredientsTab({required this.recipe});

  @override
  State<_IngredientsTab> createState() => _IngredientsTabState();
}

class _IngredientsTabState extends State<_IngredientsTab> {
  bool _expanded = false;
  late int _servings;

  @override
  void initState() {
    super.initState();
    _servings = widget.recipe.servings.clamp(1, 99);
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final scaleFactor = recipe.servings > 0 ? _servings / recipe.servings : 1.0;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
      children: [
        // ── Stats row ─────────────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.access_time_rounded,
                value: '${recipe.readyInMinutes}',
                unit: 'min',
                color: kPrimaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.people_outline,
                value: '${recipe.servings}',
                unit: 'servings',
                color: kSecondaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.kitchen_outlined,
                value: '${recipe.ingredients.length}',
                unit: 'items',
                color: const Color(0xFF43A047),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ── Serving adjuster ──────────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.people_outline,
                size: 18,
                color: kSecondaryColor,
              ),
              const SizedBox(width: 8),
              const Text(
                'Adjust servings',
                style: TextStyle(
                  color: kTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              _ServingButton(
                icon: Icons.remove,
                onTap: _servings > 1 ? () => setState(() => _servings--) : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Text(
                    '$_servings',
                    key: ValueKey(_servings),
                    style: const TextStyle(
                      color: kTextColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              _ServingButton(
                icon: Icons.add,
                onTap: _servings < 99
                    ? () => setState(() => _servings++)
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // ── Nutrition ─────────────────────────────────────────────────
        if (recipe.nutrition != null) ...[
          _sectionLabel('Nutrition per serving'),
          const SizedBox(height: 10),
          _NutritionRow(nutrition: recipe.nutrition!),
          const SizedBox(height: 24),
        ],

        // ── About (expandable summary) ─────────────────────────────────
        if (recipe.summary.isNotEmpty) ...[
          _sectionLabel('About'),
          const SizedBox(height: 8),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: Text(
              recipe.summary,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: kTextColor.withValues(alpha: 0.65),
                fontSize: 13,
                height: 1.65,
              ),
            ),
            secondChild: Text(
              recipe.summary,
              style: TextStyle(
                color: kTextColor.withValues(alpha: 0.65),
                fontSize: 13,
                height: 1.65,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _expanded ? 'Show less' : 'Read more',
                style: const TextStyle(
                  color: kPrimaryColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],

        // ── Ingredients list ──────────────────────────────────────────
        _sectionLabel('Ingredients'),
        const SizedBox(height: 12),
        ...recipe.ingredients.asMap().entries.map(
          (e) => _IngredientRow(
            ingredient: e.value,
            index: e.key,
            scaleFactor: scaleFactor,
          ),
        ),
      ],
    );
  }
}

// ── Serving size button ───────────────────────────────────────────────────────

class _ServingButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _ServingButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled
              ? kPrimaryColor.withValues(alpha: 0.10)
              : Colors.grey.withValues(alpha: 0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? kPrimaryColor : Colors.grey.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

// ── Section label helper ──────────────────────────────────────────────────────

Widget _sectionLabel(String text) => Text(
  text,
  style: const TextStyle(
    color: kTextColor,
    fontSize: 16,
    fontWeight: FontWeight.bold,
  ),
);

// ── Stat card ─────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String unit;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              color: kTextColor.withValues(alpha: 0.5),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Nutrition row ─────────────────────────────────────────────────────────────

class _NutritionRow extends StatelessWidget {
  final NutritionInfo nutrition;
  const _NutritionRow({required this.nutrition});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _MacroCard(
          label: 'Calories',
          value: nutrition.calories.toStringAsFixed(0),
          unit: 'kcal',
          color: const Color(0xFFE53935),
        ),
        const SizedBox(width: 8),
        _MacroCard(
          label: 'Fat',
          value: nutrition.fat.toStringAsFixed(1),
          unit: 'g',
          color: const Color(0xFFFB8C00),
        ),
        const SizedBox(width: 8),
        _MacroCard(
          label: 'Carbs',
          value: nutrition.carbs.toStringAsFixed(1),
          unit: 'g',
          color: const Color(0xFF7B1FA2),
        ),
        const SizedBox(width: 8),
        _MacroCard(
          label: 'Protein',
          value: nutrition.protein.toStringAsFixed(1),
          unit: 'g',
          color: const Color(0xFF1976D2),
        ),
      ],
    );
  }
}

class _MacroCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _MacroCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              unit,
              style: TextStyle(
                color: color.withValues(alpha: 0.7),
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: kTextColor.withValues(alpha: 0.55),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Ingredient row ────────────────────────────────────────────────────────────

class _IngredientRow extends StatelessWidget {
  final Ingredient ingredient;
  final int index;
  final double scaleFactor;

  const _IngredientRow({
    required this.ingredient,
    required this.index,
    this.scaleFactor = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final scaledAmount = ingredient.amount * scaleFactor;
    final amt = scaledAmount % 1 == 0
        ? scaledAmount.toInt().toString()
        : scaledAmount.toStringAsFixed(1);
    final amtLabel = ingredient.unit.isNotEmpty
        ? '$amt ${ingredient.unit}'
        : amt;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Initial circle
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: kAccentColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                ingredient.name.isNotEmpty
                    ? ingredient.name[0].toUpperCase()
                    : '·',
                style: const TextStyle(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Name
          Expanded(
            child: Text(
              ingredient.name,
              style: const TextStyle(
                color: kTextColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Amount badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              amtLabel,
              style: const TextStyle(
                color: kPrimaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Instructions tab ──────────────────────────────────────────────────────────

class _InstructionsTab extends StatelessWidget {
  final Recipe recipe;
  const _InstructionsTab({required this.recipe});

  @override
  Widget build(BuildContext context) {
    if (recipe.instructions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 64,
              color: kPrimaryColor.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'No instructions available',
              style: TextStyle(
                color: kTextColor.withValues(alpha: 0.45),
                fontSize: 15,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
      itemCount: recipe.instructions.length,
      itemBuilder: (context, i) => _StepTile(
        step: i + 1,
        text: recipe.instructions[i],
        isLast: i == recipe.instructions.length - 1,
      ),
    );
  }
}

// ── Step tile ─────────────────────────────────────────────────────────────────

class _StepTile extends StatelessWidget {
  final int step;
  final String text;
  final bool isLast;
  const _StepTile({
    required this.step,
    required this.text,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline column
          SizedBox(
            width: 42,
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: kPrimaryColor.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '$step',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            kPrimaryColor.withValues(alpha: 0.4),
                            kPrimaryColor.withValues(alpha: 0.08),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Step card
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                text,
                style: const TextStyle(
                  color: kTextColor,
                  fontSize: 14,
                  height: 1.65,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
