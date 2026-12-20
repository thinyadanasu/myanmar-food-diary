import 'package:flutter_test/flutter_test.dart';
import 'package:myanmar_food_diary/features/search/domain/recipe_search.dart';

import 'support/fixtures.dart';

void main() {
  final recipes = fixtureCatalog().recipes;

  test('filters by category', () {
    expect(filterRecipes(recipes, categoryId: 'soups').map((r) => r.id), [
      'test-soup',
    ]);
    expect(filterRecipes(recipes, categoryId: 'desserts'), isEmpty);
    expect(filterRecipes(recipes), hasLength(2));
  });

  test('searches English and Myanmar names', () {
    expect(filterRecipes(recipes, query: 'soup').single.id, 'test-soup');
    expect(filterRecipes(recipes, query: 'စမ်းသပ်').single.id, 'test-soup');
    expect(filterRecipes(recipes, query: '  BARE ').single.id, 'bare-recipe');
  });

  test('searches tags, region and ingredients', () {
    expect(filterRecipes(recipes, query: 'broth').single.id, 'test-soup');
    expect(filterRecipes(recipes, query: 'testland').single.id, 'test-soup');
    expect(filterRecipes(recipes, query: 'ဆား').single.id, 'test-soup');
  });

  test('combines query and category', () {
    expect(
      filterRecipes(recipes, query: 'soup', categoryId: 'noodles'),
      isEmpty,
    );
  });
}
