// Validates content/ and copies it into assets/content/ for bundling.
//
//   dart run tool/sync_content.dart
import 'dart:convert';
import 'dart:io';

import 'package:myanmar_food_diary/features/recipes/domain/recipe_validator.dart';

const _contentDir = '../content';
const _bundleDir = 'assets/content';

Never _fail(String message) {
  stderr.writeln(message);
  exit(1);
}

Map<String, dynamic> _readJson(File file) =>
    jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

void main() {
  final recipeDir = Directory('$_contentDir/recipes');
  if (!recipeDir.existsSync()) _fail('Missing $_contentDir/recipes');

  final categoriesFile = File('$_contentDir/categories.json');
  final categories = [
    for (final c in _readJson(categoriesFile)['categories'] as List)
      c as Map<String, dynamic>,
  ];
  final files =
      recipeDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final recipes = [
    for (final f in files) RecipeSource(f.uri.pathSegments.last, _readJson(f)),
  ];

  final issues = [
    ...validateCategories(categories),
    ...validateRecipes(
      recipes,
      categoryIds: {for (final c in categories) c['id'] as String},
      imageExists: (name) => File('$_contentDir/images/$name').existsSync(),
    ),
  ];
  if (issues.isNotEmpty) {
    stderr.writeln('Content validation failed:');
    for (final i in issues) {
      stderr.writeln('  - $i');
    }
    exit(1);
  }

  final manifest = {
    'schemaVersion': 1,
    'categories': 'categories.json',
    'recipes': [for (final r in recipes) 'recipes/${r.fileName}'],
  };
  const encoder = JsonEncoder.withIndent('  ');
  File('$_contentDir/manifest.json')
      .writeAsStringSync('${encoder.convert(manifest)}\n');

  final bundle = Directory(_bundleDir);
  if (bundle.existsSync()) bundle.deleteSync(recursive: true);
  Directory('$_bundleDir/recipes').createSync(recursive: true);
  Directory('$_bundleDir/images').createSync(recursive: true);
  File('$_bundleDir/manifest.json')
      .writeAsStringSync('${encoder.convert(manifest)}\n');
  categoriesFile.copySync('$_bundleDir/categories.json');
  for (final r in recipes) {
    File('$_contentDir/recipes/${r.fileName}')
        .copySync('$_bundleDir/recipes/${r.fileName}');
  }
  final imageDir = Directory('$_contentDir/images');
  if (imageDir.existsSync()) {
    for (final f in imageDir.listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      if (name.startsWith('.')) continue;
      f.copySync('$_bundleDir/images/$name');
    }
  }
  // Keeps the images asset directory valid when there are no photographs yet.
  File('$_bundleDir/images/.gitkeep').writeAsStringSync('');

  stdout.writeln('Bundled ${recipes.length} recipes.');
}
