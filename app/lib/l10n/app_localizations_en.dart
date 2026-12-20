// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Myanmar Food Diary';

  @override
  String get tagline => 'Home cooking, written down';

  @override
  String get navHome => 'Home';

  @override
  String get navRecipes => 'Recipes';

  @override
  String get navFavourites => 'Favourites';

  @override
  String get navSettings => 'Settings';

  @override
  String get searchHint => 'Search recipes';

  @override
  String get featuredLabel => 'Featured recipe';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get popularTitle => 'Popular recipes';

  @override
  String get seeAll => 'See all';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get addFavourite => 'Save recipe';

  @override
  String get removeFavourite => 'Remove from favourites';

  @override
  String get favouritesEmpty => 'Recipes you favourite will appear here.';

  @override
  String get settingsPlaceholder => 'Settings are coming soon.';

  @override
  String get language => 'Language';

  @override
  String get languageEnglishShort => 'EN';

  @override
  String get languageMyanmar => 'မြန်မာ';

  @override
  String get loadError => 'Could not load recipes.';

  @override
  String get retry => 'Try again';

  @override
  String get allCategories => 'All';

  @override
  String get noResults => 'No recipes found.';

  @override
  String get recipeNotFound => 'This recipe could not be found.';

  @override
  String get back => 'Back';

  @override
  String get prepTime => 'Prep';

  @override
  String get cookTime => 'Cook';

  @override
  String get servingsLabel => 'Serves';

  @override
  String get difficultyLabel => 'Difficulty';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get ingredientsTitle => 'Ingredients';

  @override
  String get instructionsTitle => 'Instructions';

  @override
  String get tipsTitle => 'Cooking tips';

  @override
  String get noIngredients => 'Ingredients have not been added yet.';

  @override
  String get noSteps => 'Cooking steps have not been added yet.';

  @override
  String servingsCount(int count) {
    return '$count servings';
  }

  @override
  String get decreaseServings => 'Fewer servings';

  @override
  String get increaseServings => 'More servings';

  @override
  String get regionLabel => 'Region';

  @override
  String get caloriesLabel => 'Calories';

  @override
  String get perServing => 'Per serving';

  @override
  String kcalValue(int count) {
    return '$count kcal';
  }

  @override
  String get nutritionEstimateNote =>
      'Calories are estimates, based on USDA food composition data.';
}
