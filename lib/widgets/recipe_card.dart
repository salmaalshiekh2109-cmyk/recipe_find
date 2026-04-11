import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../models/recipe.dart';
import '../providers/favorites_provider.dart';
import '../providers/shopping_list_provider.dart';

/// Full-image recipe card with gradient overlay, Hero transition, and
/// an animated press-scale effect.
class RecipeCard extends StatefulWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final String? heroTag;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    this.heroTag,
  });

  @override
  State<RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<RecipeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleCtrl;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 220),
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) =>
      _scaleCtrl.animateTo(0.95, curve: Curves.easeOut);

  void _onTapUp(TapUpDetails _) {
    _scaleCtrl.animateTo(1.0, curve: Curves.elasticOut);
    widget.onTap();
  }

  void _onLongPress() {
    HapticFeedback.mediumImpact();
    final list = context.read<ShoppingListProvider>();
    final already = list.hasIngredientsFromRecipe(widget.recipe.id);
    if (!already) list.addIngredientsFromRecipe(widget.recipe);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          already
              ? '${widget.recipe.title} is already in your list'
              : 'Ingredients added to shopping list',
        ),
        backgroundColor: already ? Colors.grey.shade700 : kAccentColor,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _onTapCancel() => _scaleCtrl.animateTo(1.0, curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleCtrl,
      builder: (_, child) =>
          Transform.scale(scale: _scaleCtrl.value, child: child),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onLongPress: _onLongPress,
        child: Container(
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.20),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // ── Full-bleed image ──────────────────────────────────────
                Hero(
                  tag: widget.heroTag ?? 'recipe_image_${widget.recipe.id}',
                  child: CachedNetworkImage(
                    imageUrl: widget.recipe.image,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: kSecondaryColor.withValues(alpha: 0.18),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: kPrimaryColor,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, err) => Container(
                      color: kSecondaryColor.withValues(alpha: 0.18),
                      child: const Icon(
                        Icons.restaurant,
                        color: kPrimaryColor,
                        size: 40,
                      ),
                    ),
                  ),
                ),

                // ── Gradient overlay ──────────────────────────────────────
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.08),
                        Colors.black.withValues(alpha: 0.70),
                      ],
                      stops: const [0.25, 0.5, 1.0],
                    ),
                  ),
                ),

                // ── Favourite button ──────────────────────────────────────
                Positioned(
                  top: 8,
                  right: 8,
                  child: Consumer<FavoritesProvider>(
                    builder: (ctx, favs, _) {
                      final isFav = favs.isFavorite(widget.recipe.id);
                      return GestureDetector(
                        onTap: () => favs.toggleFavorite(widget.recipe),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: isFav
                                ? kPrimaryColor.withValues(alpha: 0.85)
                                : Colors.black.withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ── Bottom info ───────────────────────────────────────────
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.recipe.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          height: 1.3,
                          shadows: [
                            Shadow(blurRadius: 6, color: Colors.black54),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _miniChip(
                            Icons.access_time_outlined,
                            '${widget.recipe.readyInMinutes} min',
                          ),
                          const SizedBox(width: 6),
                          _miniChip(
                            Icons.people_outline,
                            '${widget.recipe.servings} servings',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniChip(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.40),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: Colors.white70),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
