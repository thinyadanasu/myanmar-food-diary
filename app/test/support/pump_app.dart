import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myanmar_food_diary/app/app.dart';
import 'package:myanmar_food_diary/features/favourites/presentation/favourites_providers.dart';
import 'package:myanmar_food_diary/features/recipes/domain/recipe_repository.dart';
import 'package:myanmar_food_diary/features/recipes/presentation/recipe_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures.dart';

/// Pumps the app on a phone-sized view. Uses the bundled assets unless
/// [catalog] is given. Returns the SharedPreferences backing favourites.
Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  RecipeCatalog? catalog,
  Map<String, Object> storage = const {},
  Size size = const Size(390, 844),
}) async {
  SharedPreferences.setMockInitialValues(storage);
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (catalog != null)
          recipeRepositoryProvider.overrideWithValue(
            FakeRecipeRepository(catalog),
          ),
      ],
      child: const MyanmarFoodDiaryApp(),
    ),
  );
  // Bundled assets load on the real event loop.
  if (catalog == null) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
  }
  await tester.pump();
  await tester.pumpAndSettle();
  return prefs;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}
