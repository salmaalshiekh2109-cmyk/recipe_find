# Recipe Finder

A modern Flutter recipe app with live Spoonacular integration, favorites, recently viewed recipes, and an interactive shopping list.

## Features

- Browse and search live recipes from Spoonacular
- Category filter chips with quick sorting options
- Rich recipe details with ingredients, nutrition, and instructions
- Serving adjuster that rescales ingredient quantities
- Favorites screen with persistent saved recipes
- Recently viewed recipes strip
- Shopping list with grouped items, progress tracking, and custom item entry
- Pull-to-refresh on browse and quick add to shopping list from cards

## Tech Stack

- Flutter + Dart
- Provider for state management
- SharedPreferences for local persistence
- http for API calls
- cached_network_image for image loading/caching
- google_fonts for typography

## Setup

1. Install Flutter SDK and verify setup:

```bash
flutter doctor
```

2. Install dependencies:

```bash
flutter pub get
```

3. Configure API key:

- Copy [lib/secrets.example.dart](lib/secrets.example.dart) to [lib/secrets.dart](lib/secrets.dart)
- Add your Spoonacular API key to `spoonacularApiKey`

4. Run the app:

```bash
flutter run
```

## API Notes

- The app uses Spoonacular when a valid key is configured.
- If no key is provided, it falls back to built-in sample recipes.
- `lib/secrets.dart` is intentionally gitignored and should not be committed.

## Project Structure

- [lib/screens](lib/screens): UI screens
- [lib/widgets](lib/widgets): reusable UI components
- [lib/providers](lib/providers): app state providers
- [lib/models](lib/models): data models
- [lib/services](lib/services): API and sample data services

## Useful Commands

```bash
flutter analyze
flutter test
```
