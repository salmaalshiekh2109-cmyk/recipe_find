import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../providers/favorites_provider.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().favorites;

    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // ── Gradient header ────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 140,
            backgroundColor: kPrimaryColor,
            foregroundColor: Colors.white,
            title: const Text('Favourites'),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Container(
                decoration: const BoxDecoration(gradient: kHeaderGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.favorite_border,
                                color: Colors.white70, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              'Favourites',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          favorites.isEmpty
                              ? 'No saved recipes'
                              : '${favorites.length} saved recipe${favorites.length == 1 ? '' : 's'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Empty state ────────────────────────────────────────────────
          if (favorites.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite_border,
                        size: 80,
                        color: kPrimaryColor.withValues(alpha: 0.25)),
                    const SizedBox(height: 16),
                    const Text(
                      'No favourites yet',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: kTextColor),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the heart on any recipe\nto save it here.',
                      style: TextStyle(
                          fontSize: 13,
                          color: kTextColor.withValues(alpha: 0.45),
                          height: 1.6),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 24),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => RecipeCard(
                    recipe: favorites[i],
                    heroTag: 'fav_recipe_image_${favorites[i].id}',
                    onTap: () => Navigator.push(
                      context,
                      slideRoute(RecipeDetailScreen(
                        recipe: favorites[i],
                        heroTag: 'fav_recipe_image_${favorites[i].id}',
                      )),
                    ),
                  ),
                  childCount: favorites.length,
                ),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.78,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
