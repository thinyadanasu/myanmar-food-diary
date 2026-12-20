import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:myanmar_food_diary/features/categories/domain/category.dart';
import 'package:myanmar_food_diary/features/recipes/domain/recipe.dart';
import 'package:myanmar_food_diary/features/recipes/domain/recipe_repository.dart';

/// Test-only recipe with full content. Not real recipe data.
const fixtureRecipeJson = <String, dynamic>{
  'id': 'test-soup',
  'categoryId': 'soups',
  'name': {'en': 'Test Soup', 'my': 'စမ်းသပ်ဟင်းချို'},
  'description': {'en': 'A fixture soup.', 'my': 'စမ်းသပ်ရန်'},
  'prepMinutes': 10,
  'cookMinutes': 20,
  'servings': 2,
  'difficulty': 'easy',
  'region': 'Testland',
  'tags': ['fixture', 'broth'],
  'ingredients': [
    {
      'name': {'en': 'Water', 'my': 'ရေ'},
      'quantity': 1.5,
      'unit': 'cups',
    },
    {
      'name': {'en': 'Salt', 'my': 'ဆား'},
    },
  ],
  'steps': [
    {
      'stepNumber': 2,
      'instruction': {'en': 'Simmer.', 'my': 'ပြုတ်ပါ။'},
    },
    {
      'stepNumber': 1,
      'instruction': {'en': 'Boil water.', 'my': 'ရေပြုတ်ပါ။'},
    },
  ],
  'tips': [
    {'en': 'Taste first.', 'my': 'အရင်စမ်းကြည့်ပါ။'},
  ],
  'image': 'missing-photo.jpg',
  'nutrition': {'caloriesPerServing': 250, 'basis': 'Test fixture.'},
};

const fixtureCategoriesJson = <String, dynamic>{
  'categories': [
    {
      'id': 'soups',
      'name': {'en': 'Soups', 'my': 'ဟင်းချို'},
      'icon': 'local_cafe',
    },
    {
      'id': 'noodles',
      'name': {'en': 'Noodles', 'my': 'ခေါက်ဆွဲ'},
      'icon': 'ramen_dining',
    },
  ],
};

const emptyRecipeJson = <String, dynamic>{
  'id': 'bare-recipe',
  'categoryId': 'noodles',
  'name': {'en': 'Bare Noodles', 'my': 'ခေါက်ဆွဲ'},
  'description': {'en': 'Nothing else yet.', 'my': 'မရှိသေးပါ'},
};

Recipe fixtureRecipe() => Recipe.fromJson(fixtureRecipeJson);
Recipe bareRecipe() => Recipe.fromJson(emptyRecipeJson);

RecipeCatalog fixtureCatalog() => RecipeCatalog(
  categories: [
    for (final c in fixtureCategoriesJson['categories'] as List)
      Category.fromJson(c as Map<String, dynamic>),
  ],
  recipes: [fixtureRecipe(), bareRecipe()],
);

class FakeRecipeRepository implements RecipeRepository {
  FakeRecipeRepository(this.catalog);

  final RecipeCatalog catalog;

  @override
  Future<RecipeCatalog> load() async => catalog;
}

/// In-memory asset bundle keyed by full asset path.
class MapAssetBundle extends CachingAssetBundle {
  MapAssetBundle(Map<String, Object> files)
    : _files = {
        for (final e in files.entries)
          e.key: e.value is String ? e.value as String : jsonEncode(e.value),
      };

  final Map<String, String> _files;

  @override
  Future<ByteData> load(String key) async {
    final data = _files[key];
    if (data == null) throw Exception('Unable to load asset: $key');
    final bytes = Uint8List.fromList(utf8.encode(data));
    return ByteData.view(bytes.buffer);
  }
}
