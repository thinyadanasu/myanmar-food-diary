import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:myanmar_food_diary/features/recipes/domain/recipe_validator.dart';

import 'support/fixtures.dart';

RecipeSource source(Map<String, dynamic> json, [String? file]) =>
    RecipeSource(file ?? '${json['id']}.json', json);

List<String> check(
  List<RecipeSource> recipes, {
  bool Function(String)? imageExists,
}) => [
  for (final i in validateRecipes(
    recipes,
    categoryIds: {'soups', 'noodles'},
    imageExists: imageExists ?? (_) => true,
  ))
    i.message,
];

/// The shared fixture has out-of-order steps (to test sorting on load).
final validRecipeJson = {
  ...fixtureRecipeJson,
  'steps': [for (final s in (fixtureRecipeJson['steps'] as List).reversed) s],
};

void main() {
  test('accepts valid content', () {
    expect(check([source(validRecipeJson), source(emptyRecipeJson)]), isEmpty);
  });

  test('reports duplicate ids and unknown categories', () {
    final problems = check([
      source(validRecipeJson),
      source({...validRecipeJson, 'categoryId': 'ghosts'}, 'other.json'),
    ]);
    expect(problems, contains('duplicate recipe id'));
    expect(problems, contains('unknown categoryId "ghosts"'));
    expect(problems.any((p) => p.contains('file name must match id')), isTrue);
  });

  test('reports missing required fields', () {
    final problems = check([
      source({'id': 'x-y'}),
    ]);
    expect(problems, contains('categoryId is required'));
    expect(problems, contains('name.en and name.my are required'));
    expect(
      problems,
      contains('description.en and description.my are required'),
    );
  });

  test('reports missing images', () {
    final problems = check([
      source(validRecipeJson),
    ], imageExists: (_) => false);
    expect(problems.single, contains('missing-photo.jpg'));
  });

  test('checks ingredient quantities', () {
    final problems = check([
      source({
        ...emptyRecipeJson,
        'ingredients': [
          {
            'name': {'en': 'A', 'my': 'က'},
            'quantity': 0,
            'unit': 'g',
          },
          {
            'name': {'en': 'B', 'my': 'ခ'},
            'quantity': 2,
          },
          {
            'name': {'en': 'C'},
          },
        ],
      }),
    ]);
    expect(problems, hasLength(3));
  });

  test('validates nutrition and ingredient state', () {
    expect(
      check([
        source({
          ...emptyRecipeJson,
          'nutrition': {'caloriesPerServing': 320, 'basis': 'ok'},
        }),
      ]),
      isEmpty,
    );
    for (final bad in [
      {'caloriesPerServing': 0},
      {'caloriesPerServing': -5},
      {'caloriesPerServing': 9000},
      {'caloriesPerServing': 'many'},
      {'basis': 'missing calories'},
      'text',
    ]) {
      expect(
        check([
          source({...emptyRecipeJson, 'nutrition': bad}),
        ]),
        isNotEmpty,
        reason: '$bad',
      );
    }
    final problems = check([
      source({
        ...emptyRecipeJson,
        'ingredients': [
          {
            'name': {'en': 'A', 'my': 'က'},
            'state': 'frozen',
          },
        ],
      }),
    ]);
    expect(problems.single, contains('state must be one of'));
  });

  test('checks cooking step ordering', () {
    final steps = [
      {
        'stepNumber': 1,
        'instruction': {'en': 'a', 'my': 'က'},
      },
      {
        'stepNumber': 3,
        'instruction': {'en': 'b', 'my': 'ခ'},
      },
    ];
    final problems = check([
      source({...emptyRecipeJson, 'steps': steps}),
    ]);
    expect(problems.single, contains('step #2 must have stepNumber 2'));
  });

  test('the real content/ directory is valid', () {
    final categories =
        jsonDecode(
              File('../content/categories.json').readAsStringSync(),
            )['categories']
            as List;
    expect(
      validateCategories([
        for (final c in categories) c as Map<String, dynamic>,
      ]),
      isEmpty,
    );
    final recipes = [
      for (final f in Directory(
        '../content/recipes',
      ).listSync().whereType<File>())
        RecipeSource(
          f.uri.pathSegments.last,
          jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
        ),
    ];
    expect(recipes, hasLength(10));
    expect(
      validateRecipes(
        recipes,
        categoryIds: {for (final c in categories) (c as Map)['id'] as String},
        imageExists: (n) => File('../content/images/$n').existsSync(),
      ),
      isEmpty,
    );
  });
}
