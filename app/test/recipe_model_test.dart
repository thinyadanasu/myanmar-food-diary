import 'package:flutter_test/flutter_test.dart';
import 'package:myanmar_food_diary/features/recipes/domain/ingredient.dart';
import 'package:myanmar_food_diary/features/recipes/domain/recipe.dart';

import 'support/fixtures.dart';

void main() {
  group('Recipe.fromJson', () {
    test('parses bilingual content, ingredients, tips and image path', () {
      final r = fixtureRecipe();
      expect(r.id, 'test-soup');
      expect(r.localizedName('en'), 'Test Soup');
      expect(r.localizedName('my'), 'စမ်းသပ်ဟင်းချို');
      expect(r.totalMinutes, 30);
      expect(r.difficulty, Difficulty.easy);
      expect(r.ingredients, hasLength(2));
      expect(r.ingredients.first.quantity, 1.5);
      expect(r.tips.single.en, 'Taste first.');
      expect(r.image, '${bundledImageDir}missing-photo.jpg');
    });

    test('sorts steps by step number', () {
      expect(fixtureRecipe().steps.map((s) => s.stepNumber), [1, 2]);
    });

    test('tolerates missing optional content', () {
      final r = bareRecipe();
      expect(r.ingredients, isEmpty);
      expect(r.steps, isEmpty);
      expect(r.tips, isEmpty);
      expect(r.image, isNull);
      expect(r.totalMinutes, isNull);
      expect(r.servings, isNull);
      expect(r.difficulty, isNull);
    });

    test('falls back to English when the Myanmar text is empty', () {
      final r = Recipe.fromJson({
        ...emptyRecipeJson,
        'name': {'en': 'Only English', 'my': ''},
      });
      expect(r.localizedName('my'), 'Only English');
    });

    test('parses nutrition and ingredient state', () {
      final r = fixtureRecipe();
      expect(r.nutrition?.caloriesPerServing, 250);
      expect(r.nutrition?.totalCalories(4), 1000);
      expect(
        Recipe.fromJson({
          ...fixtureRecipeJson,
          'ingredients': [
            {
              'name': {'en': 'Egg', 'my': 'ဥ'},
              'state': 'raw',
            },
          ],
        }).ingredients.single.state,
        'raw',
      );
    });

    test('recipes without valid nutrition still parse', () {
      expect(bareRecipe().nutrition, isNull);
      for (final bad in [
        {'caloriesPerServing': 0},
        {'caloriesPerServing': 'lots'},
        {'basis': 'no calories'},
        'text',
      ]) {
        expect(
          Recipe.fromJson({...emptyRecipeJson, 'nutrition': bad}).nutrition,
          isNull,
        );
      }
    });
  });

  group('ingredient quantities', () {
    final water = fixtureRecipe().ingredients.first;
    final salt = fixtureRecipe().ingredients.last;

    test('scale with servings', () {
      expect(water.scaledQuantity(2, 4), 3.0);
      expect(water.scaledQuantity(2, 1), 0.75);
      expect(water.quantityLabel(2, 2), '1½ cups');
      expect(water.quantityLabel(2, 4), '3 cups');
    });

    test('unquantified ingredients stay unquantified', () {
      expect(salt.scaledQuantity(2, 6), isNull);
      expect(salt.quantityLabel(2, 6), '');
    });

    test('formats fractions and decimals', () {
      expect(formatQuantity(0.25), '¼');
      expect(formatQuantity(2.75), '2¾');
      expect(formatQuantity(1.333), '1.33');
      expect(formatQuantity(4), '4');
    });
  });
}
