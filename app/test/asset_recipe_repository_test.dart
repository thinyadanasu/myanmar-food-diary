import 'package:flutter_test/flutter_test.dart';
import 'package:myanmar_food_diary/features/recipes/data/asset_recipe_repository.dart';

import 'support/fixtures.dart';

void main() {
  Map<String, Object> files({
    List<String>? recipes,
    Map<String, Object>? extra,
  }) => {
    'assets/content/manifest.json': {
      'schemaVersion': 1,
      'categories': 'categories.json',
      'recipes':
          recipes ?? ['recipes/test-soup.json', 'recipes/bare-recipe.json'],
    },
    'assets/content/categories.json': fixtureCategoriesJson,
    'assets/content/recipes/test-soup.json': fixtureRecipeJson,
    'assets/content/recipes/bare-recipe.json': emptyRecipeJson,
    ...?extra,
  };

  test('loads categories and recipes listed in the manifest', () async {
    final catalog = await AssetRecipeRepository(bundle: MapAssetBundle(files()))
        .load();
    expect(catalog.categories.map((c) => c.id), ['soups', 'noodles']);
    expect(catalog.recipes.map((r) => r.id), ['test-soup', 'bare-recipe']);
    expect(catalog.byId('bare-recipe')?.localizedName('en'), 'Bare Noodles');
    expect(catalog.byId('nope'), isNull);
  });

  test('skips missing, malformed and duplicate recipes', () async {
    final catalog = await AssetRecipeRepository(
      bundle: MapAssetBundle(
        files(
          recipes: [
            'recipes/test-soup.json',
            'recipes/gone.json',
            'recipes/broken.json',
            'recipes/test-soup.json',
          ],
          extra: {'assets/content/recipes/broken.json': '{not json'},
        ),
      ),
    ).load();
    expect(catalog.recipes.map((r) => r.id), ['test-soup']);
  });

  test('featured falls back to the first recipe', () async {
    final catalog = await AssetRecipeRepository(bundle: MapAssetBundle(files()))
        .load();
    expect(catalog.featured?.id, 'test-soup');
  });

  test('a missing manifest is reported as an error', () {
    expect(
      AssetRecipeRepository(bundle: MapAssetBundle({})).load(),
      throwsA(anything),
    );
  });
}
