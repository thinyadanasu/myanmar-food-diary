// Estimates calories per serving for every recipe in content/recipes/ from
// content/nutrition/ingredient-energy.json.
//
//   dart run tool/estimate_calories.dart           print a report
//   dart run tool/estimate_calories.dart --write   also store `nutrition` in
//                                                  each fully resolved recipe
import 'dart:convert';
import 'dart:io';

import 'package:myanmar_food_diary/features/nutrition/domain/calorie_estimator.dart';
import 'package:myanmar_food_diary/features/recipes/domain/recipe.dart';

const _contentDir = '../content';

void main(List<String> args) {
  final write = args.contains('--write');
  final reference = EnergyReference.fromJson(
    jsonDecode(
      File('$_contentDir/nutrition/ingredient-energy.json').readAsStringSync(),
    ) as Map<String, dynamic>,
  );
  final referenceIssues = reference.validate();
  if (referenceIssues.isNotEmpty) {
    stderr.writeln('Nutrition reference is invalid:');
    for (final i in referenceIssues) {
      stderr.writeln('  - $i');
    }
    exit(1);
  }
  final files =
      Directory('$_contentDir/recipes')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  const encoder = JsonEncoder.withIndent('  ');
  for (final file in files) {
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final recipe = Recipe.fromJson(json);
    final estimate = estimateCalories(recipe, reference);
    stdout.writeln('${recipe.id} (${estimate.servings} servings)');
    if (estimate.isComplete) {
      stdout.writeln(
        '  total ${estimate.totalKcal.round()} kcal, '
        '${estimate.kcalPerServing.toStringAsFixed(1)} kcal/serving '
        '-> ${estimate.roundedKcalPerServing}',
      );
      for (final o in estimate.otherSources) {
        stdout.writeln('  source: $o');
      }
      for (final p in estimate.proxies) {
        stdout.writeln('  proxy: $p');
      }
      for (final e in estimate.exclusions) {
        stdout.writeln('  not counted: $e');
      }
      if (write) {
        json['nutrition'] = {
          'caloriesPerServing': estimate.roundedKcalPerServing,
          'basis': estimate.basis,
        };
        file.writeAsStringSync('${encoder.convert(json)}\n');
      }
    } else {
      stdout.writeln('  NOT ESTIMATED:');
      for (final u in estimate.unresolved) {
        stdout.writeln('    - $u');
      }
    }
  }
}
