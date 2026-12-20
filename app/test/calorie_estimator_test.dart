import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:myanmar_food_diary/features/nutrition/domain/calorie_estimator.dart';
import 'package:myanmar_food_diary/features/recipes/domain/recipe.dart';

Recipe recipe(List<Map<String, dynamic>> ingredients, {int servings = 2}) =>
    Recipe.fromJson({
      'id': 'calc-test',
      'categoryId': 'soups',
      'name': {'en': 'Calc', 'my': 'တွက်'},
      'description': {'en': 'x', 'my': 'x'},
      'servings': servings,
      'ingredients': ingredients,
    });

Map<String, dynamic> ing(
  String name,
  num? quantity,
  String? unit, {
  String? state,
}) => {
  'name': {'en': name, 'my': name},
  'quantity': ?quantity,
  'unit': ?unit,
  'state': ?state,
};

final reference = EnergyReference.fromJson({
  'ingredients': {
    'Oil': {
      'kcal100': 900,
      'grams': {'tbsp': 10},
    },
    'Rice': {'kcal100': 100},
    'Egg:raw': {
      'kcal100': 150,
      'grams': {'pcs': 50},
    },
    'Egg:cooked': {
      'kcal100': 160,
      'grams': {'pcs': 50},
    },
    'Flour': {'kcal100': 350, 'proxy': true, 'description': 'Closest flour'},
    'Leaf': {'exclude': true, 'reason': 'no data'},
    'Water': {
      'kcal100': 0,
      'grams': {'ml': 1},
    },
  },
});

void main() {
  group('estimateCalories', () {
    test('converts units to grams and divides by the original servings', () {
      final e = estimateCalories(
        recipe([
          ing('Oil', 2, 'tbsp'), // 20 g -> 180 kcal
          ing('Rice', 200, 'g'), // 200 kcal
          ing('Egg', 2, 'pcs', state: 'raw'), // 100 g -> 150 kcal
          ing('Water', 500, 'ml'),
        ], servings: 4),
        reference,
      );
      expect(e.isComplete, isTrue);
      expect(e.totalKcal, 530);
      expect(e.kcalPerServing, 132.5);
      expect(e.roundedKcalPerServing, 135);
    });

    test('uses the ingredient state to pick the data', () {
      expect(
        estimateCalories(
          recipe([ing('Egg', 1, 'pcs', state: 'cooked')]),
          reference,
        ).totalKcal,
        80,
      );
    });

    test('reports proxies and exclusions', () {
      final e = estimateCalories(
        recipe([ing('Flour', 100, 'g'), ing('Leaf', 3, 'pcs')]),
        reference,
      );
      expect(e.isComplete, isTrue);
      expect(e.proxies.single, contains('Closest flour'));
      expect(e.exclusions.single, contains('Leaf'));
      expect(e.basis, contains('Not counted'));
    });

    test('does not estimate when data or state is missing', () {
      final e = estimateCalories(
        recipe([
          ing('Rice', 100, 'g'),
          ing('Egg', 1, 'pcs'), // state not specified, only Egg:raw/cooked
          ing('Mystery', 5, 'g'),
        ]),
        reference,
      );
      expect(e.isComplete, isFalse);
      expect(e.unresolved, hasLength(2));
    });

    test('does not estimate with an unknown unit or missing quantity', () {
      expect(
        estimateCalories(recipe([ing('Oil', 1, 'cup')]), reference).isComplete,
        isFalse,
      );
      expect(
        estimateCalories(
          recipe([ing('Rice', null, null)]),
          reference,
        ).isComplete,
        isFalse,
      );
    });
  });

  test('reference entries declare a source type and URL', () {
    final real = EnergyReference.fromJson(
      jsonDecode(
        File('../content/nutrition/ingredient-energy.json').readAsStringSync(),
      ) as Map<String, dynamic>,
    );
    expect(real.validate(), isEmpty);
    final ngapi = real.lookup('Ngapi fish paste', null)!;
    expect(ngapi.sourceType, 'proxy');
    expect(ngapi.gramsPerUnit['tsp'], 5);
    expect(real.lookup('Pork belly', 'raw')?.kcalPer100g, 518);
    expect(real.lookup('Dried rice noodles', 'dried')?.sourceId, 'FDC 169742');
  });

  test('reference validation rejects unsourced entries', () {
    final bad = EnergyReference.fromJson({
      'ingredients': {
        'No type': {'kcal100': 100},
        'No url': {'sourceType': 'product_label', 'kcal100': 100},
        'Bad proxy': {
          'sourceType': 'proxy',
          'sourceUrl': 'https://example.com',
          'kcal100': 100,
        },
        'Fine': {'sourceType': 'definition', 'kcal100': 0},
      },
    });
    expect(bad.validate(), hasLength(3));
  });

  test('stored nutrition in content/ matches the estimator', () {
    final reference = EnergyReference.fromJson(
      jsonDecode(
        File('../content/nutrition/ingredient-energy.json').readAsStringSync(),
      ) as Map<String, dynamic>,
    );
    var checked = 0;
    for (final f in Directory(
      '../content/recipes',
    ).listSync().whereType<File>()) {
      final r = Recipe.fromJson(
        jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
      );
      if (r.nutrition == null) continue;
      final e = estimateCalories(r, reference);
      expect(e.isComplete, isTrue, reason: '${r.id}: ${e.unresolved}');
      expect(
        r.nutrition!.caloriesPerServing,
        e.roundedKcalPerServing,
        reason:
            '${r.id} is out of date; run tool/estimate_calories.dart --write',
      );
      checked++;
    }
    expect(checked, greaterThan(0));
  });
}
