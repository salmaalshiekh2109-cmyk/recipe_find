import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../providers/shopping_list_provider.dart';
import 'browse_screen.dart';
import 'favorites_screen.dart';
import 'shopping_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  static const _pages = <Widget>[
    BrowseScreen(),
    FavoritesScreen(),
    ShoppingListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final pending = context.watch<ShoppingListProvider>().pendingCount;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.white,
        elevation: 8,
        height: 66,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: kPrimaryColor.withValues(alpha: 0.12),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore, color: kPrimaryColor),
            label: 'Browse',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: kPrimaryColor),
            label: 'Favourites',
          ),
          NavigationDestination(
            label: 'Shopping',
            icon: _cartBadge(pending, false),
            selectedIcon: _cartBadge(pending, true),
          ),
        ],
      ),
    );
  }

  Widget _cartBadge(int count, bool active) {
    final icon = Icon(
      active ? Icons.shopping_cart : Icons.shopping_cart_outlined,
      color: active ? kPrimaryColor : null,
    );
    if (count == 0) return icon;
    return Badge(
      label: Text(count > 99 ? '99+' : '$count'),
      backgroundColor: kAccentColor,
      textColor: Colors.white,
      child: icon,
    );
  }
}
