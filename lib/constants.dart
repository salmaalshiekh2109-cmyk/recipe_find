import 'package:flutter/material.dart';
import 'secrets.dart';

// ── Spoonacular API ──────────────────────────────────────────────────────────
// Get a free key at https://spoonacular.com/food-api
// Without a key the app uses the built-in sample recipe database.
const String kSpoonacularApiKey = spoonacularApiKey;

// ── Brand colours ────────────────────────────────────────────────────────────
const Color kPrimaryColor = Color(0xFFBF360C);
const Color kSecondaryColor = Color(0xFFFF8A65);
const Color kAccentColor = Color(0xFFFFC107);
const Color kBackgroundColor = Color(0xFFFFF3E0);
const Color kTextColor = Color(0xFF3E2723);

// ── Gradients ────────────────────────────────────────────────────────────────
const LinearGradient kHeaderGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF6D1000), Color(0xFFBF360C), Color(0xFFE64A19)],
  stops: [0.0, 0.55, 1.0],
);

// ── Navigation helper ────────────────────────────────────────────────────────
/// Slide-from-right page transition used for all detail pushes.
Route<T> slideRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, animation, _, child) => SlideTransition(
    position: Tween(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
    child: child,
  ),
  transitionDuration: const Duration(milliseconds: 300),
);
