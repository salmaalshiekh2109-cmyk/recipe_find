import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../providers/recipe_provider.dart';
import '../providers/recently_viewed_provider.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

enum _SortBy { none, quickest, az }

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

// ── Category quick-filters ────────────────────────────────────────────────────
const _kCategories = [
  ('All', '', '🍽️'),
  ('Pasta', 'pasta', '🍝'),
  ('Chicken', 'chicken', '🍗'),
  ('Vegetarian', 'vegetarian', '🥦'),
  ('Salad', 'salad', '🥗'),
  ('Breakfast', 'breakfast', '🍳'),
  ('Desserts', 'dessert', '🍰'),
  ('Seafood', 'seafood', '🦞'),
];

class _BrowseScreenState extends State<BrowseScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;
  int _selectedCategory = 0;
  _SortBy _sortBy = _SortBy.none;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().loadRecipes();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    if (value.isNotEmpty) setState(() => _selectedCategory = -1);
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (value.isEmpty) {
        context.read<RecipeProvider>().clearSearch();
      } else {
        context.read<RecipeProvider>().searchRecipes(value);
      }
    });
  }

  void _selectCategory(int index) {
    setState(() => _selectedCategory = index);
    final (_, query, _) = _kCategories[index];
    _searchController.clear();
    if (query.isEmpty) {
      context.read<RecipeProvider>().clearSearch();
    } else {
      context.read<RecipeProvider>().searchRecipes(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final recents = context.watch<RecentlyViewedProvider>().recipes;

    // Apply sort
    final rawRecipes = provider.isSearching
        ? provider.searchResults
        : provider.recipes;
    final recipes = [...rawRecipes]
      ..sort((a, b) {
        return switch (_sortBy) {
          _SortBy.quickest => a.readyInMinutes.compareTo(b.readyInMinutes),
          _SortBy.az => a.title.compareTo(b.title),
          _SortBy.none => 0,
        };
      });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        body: RefreshIndicator(
          color: kPrimaryColor,
          onRefresh: () => context.read<RecipeProvider>().loadRecipes(),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // ── Gradient header ─────────────────────────────────────────────
              SliverAppBar(
                pinned: true,
                snap: false,
                floating: false,
                expandedHeight: 120,
                backgroundColor: kPrimaryColor,
                foregroundColor: Colors.white,
                systemOverlayStyle: SystemUiOverlayStyle.light,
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
                                const Icon(
                                  Icons.restaurant_menu,
                                  color: Colors.white70,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Recipe Finder',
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
                            const Text(
                              'What shall we cook?',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Pinned search bar ──────────────────────────────────────────
              SliverPersistentHeader(
                pinned: true,
                delegate: _SearchBarDelegate(
                  controller: _searchController,
                  isLoading: provider.status == RecipeStatus.loading,
                  onChanged: (v) {
                    if (v.isNotEmpty) setState(() => _selectedCategory = -1);
                    _onSearchChanged(v);
                  },
                  onClear: () {
                    _searchController.clear();
                    setState(() => _selectedCategory = 0);
                    context.read<RecipeProvider>().clearSearch();
                  },
                ),
              ),

              // ── Category chips ─────────────────────────────────────────────
              SliverPersistentHeader(
                pinned: true,
                delegate: _ChipHeaderDelegate(
                  selectedIndex: _selectedCategory,
                  onSelect: _selectCategory,
                ),
              ),

              // ── Recently viewed strip ─────────────────────────────────────
              if (!provider.isSearching && recents.isNotEmpty)
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                        child: Text(
                          'Recently Viewed',
                          style: TextStyle(
                            color: kTextColor.withValues(alpha: 0.55),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 130,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                          itemCount: recents.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, i) => _RecentCard(
                            recipe: recents[i],
                            onTap: () => Navigator.push(
                              context,
                              slideRoute(
                                RecipeDetailScreen(recipe: recents[i]),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),

              // ── Result count + sort ───────────────────────────────────────
              if (recipes.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        Text(
                          provider.isSearching
                              ? '${recipes.length} result${recipes.length == 1 ? '' : 's'} found'
                              : '${recipes.length} recipe${recipes.length == 1 ? '' : 's'}',
                          style: TextStyle(
                            color: kTextColor.withValues(alpha: 0.45),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const Spacer(),
                        _SortChip(
                          label: '⚡ Quickest',
                          selected: _sortBy == _SortBy.quickest,
                          onTap: () => setState(
                            () => _sortBy = _sortBy == _SortBy.quickest
                                ? _SortBy.none
                                : _SortBy.quickest,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _SortChip(
                          label: 'A→Z',
                          selected: _sortBy == _SortBy.az,
                          onTap: () => setState(
                            () => _sortBy = _sortBy == _SortBy.az
                                ? _SortBy.none
                                : _SortBy.az,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // ── Recipe grid ────────────────────────────────────────────────
              if (provider.status == RecipeStatus.loading && recipes.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: kPrimaryColor),
                  ),
                )
              else if (provider.status == RecipeStatus.error && recipes.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: kPrimaryColor,
                          size: 52,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Could not load recipes',
                          style: TextStyle(color: kTextColor, fontSize: 16),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: () =>
                              context.read<RecipeProvider>().loadRecipes(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (recipes.isEmpty && provider.isSearching)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          color: kPrimaryColor.withValues(alpha: 0.45),
                          size: 64,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'No recipes found',
                          style: TextStyle(color: kTextColor, fontSize: 16),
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
                      (context, i) => SizedBox(
                        height: 210,
                        child: RecipeCard(
                          recipe: recipes[i],
                          onTap: () => Navigator.push(
                            context,
                            slideRoute(RecipeDetailScreen(recipe: recipes[i])),
                          ),
                        ),
                      ),
                      childCount: recipes.length,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.78,
                          crossAxisSpacing: 0,
                          mainAxisSpacing: 0,
                        ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Persistent chip header delegate ──────────────────────────────────────────
class _ChipHeaderDelegate extends SliverPersistentHeaderDelegate {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _ChipHeaderDelegate({
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  double get minExtent => 56;
  @override
  double get maxExtent => 56;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: kBackgroundColor,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: _kCategories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (label, _, emoji) = _kCategories[i];
          final selected = i == selectedIndex;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: selected ? kPrimaryColor : Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: kPrimaryColor.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onSelect(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        color: selected ? Colors.white : kTextColor,
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  bool shouldRebuild(_ChipHeaderDelegate old) =>
      old.selectedIndex != selectedIndex;
}

// ── Search bar delegate (pinned SliverPersistentHeader) ───────────────────────

class _SearchBarDelegate extends SliverPersistentHeaderDelegate {
  final TextEditingController controller;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBarDelegate({
    required this.controller,
    required this.isLoading,
    required this.onChanged,
    required this.onClear,
  });

  @override
  double get minExtent => 68;
  @override
  double get maxExtent => 68;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return _SearchBarContent(
      controller: controller,
      isLoading: isLoading,
      onChanged: onChanged,
      onClear: onClear,
      elevated: overlapsContent,
    );
  }

  @override
  bool shouldRebuild(_SearchBarDelegate old) =>
      old.isLoading != isLoading || old.controller != controller;
}

class _SearchBarContent extends StatefulWidget {
  final TextEditingController controller;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool elevated;

  const _SearchBarContent({
    required this.controller,
    required this.isLoading,
    required this.onChanged,
    required this.onClear,
    required this.elevated,
  });

  @override
  State<_SearchBarContent> createState() => _SearchBarContentState();
}

class _SearchBarContentState extends State<_SearchBarContent> {
  final _focus = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _hasFocus = _focus.hasFocus);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: kBackgroundColor,
        boxShadow: widget.elevated
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : [],
      ),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: widget.controller,
        builder: (context, value, _) {
          final hasText = value.text.isNotEmpty;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _hasFocus
                    ? kPrimaryColor.withValues(alpha: 0.55)
                    : Colors.transparent,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _hasFocus
                      ? kPrimaryColor.withValues(alpha: 0.14)
                      : Colors.black.withValues(alpha: 0.07),
                  blurRadius: _hasFocus ? 12 : 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                style: const TextStyle(
                  color: kTextColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                cursorColor: kPrimaryColor,
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: 'Search recipes, ingredients…',
                  hintStyle: TextStyle(
                    color: kTextColor.withValues(alpha: 0.38),
                    fontSize: 14,
                  ),
                  prefixIcon: widget.isLoading
                      ? Padding(
                          padding: const EdgeInsets.all(13),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: kPrimaryColor,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.search_rounded,
                          color: _hasFocus
                              ? kPrimaryColor
                              : kTextColor.withValues(alpha: 0.35),
                          size: 22,
                        ),
                  suffixIcon: hasText
                      ? IconButton(
                          icon: Icon(
                            Icons.cancel_rounded,
                            color: kTextColor.withValues(alpha: 0.30),
                            size: 20,
                          ),
                          onPressed: widget.onClear,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                onChanged: widget.onChanged,
              ),
            ), // ClipRRect
          );
        },
      ),
    );
  }
}

// ── Sort chip ─────────────────────────────────────────────────────────────────

class _SortChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? kPrimaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? kPrimaryColor.withValues(alpha: 0.30)
                  : Colors.black.withValues(alpha: 0.06),
              blurRadius: selected ? 8 : 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : kTextColor.withValues(alpha: 0.60),
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ── Recently viewed card ──────────────────────────────────────────────────────

class _RecentCard extends StatelessWidget {
  final dynamic recipe;
  final VoidCallback onTap;

  const _RecentCard({required this.recipe, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image
              recipe.image.isNotEmpty
                  ? Image.network(
                      recipe.image,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        color: kSecondaryColor.withValues(alpha: 0.25),
                        child: const Icon(
                          Icons.restaurant,
                          color: Colors.white54,
                          size: 32,
                        ),
                      ),
                    )
                  : Container(
                      color: kSecondaryColor.withValues(alpha: 0.25),
                      child: const Icon(
                        Icons.restaurant,
                        color: Colors.white54,
                        size: 32,
                      ),
                    ),
              // Gradient overlay
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                    stops: [0.35, 1.0],
                  ),
                ),
              ),
              // Title
              Positioned(
                left: 8,
                right: 8,
                bottom: 8,
                child: Text(
                  recipe.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
