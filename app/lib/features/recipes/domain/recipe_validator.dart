/// Pure-Dart content validation, shared by tool/sync_content.dart and tests.
library;

const _difficulties = {'easy', 'medium', 'hard'};
const _ingredientStates = {'raw', 'cooked', 'dried', 'prepared'};
final _idPattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

class ContentIssue {
  const ContentIssue(this.source, this.message);

  final String source;
  final String message;

  @override
  String toString() => '$source: $message';
}

class RecipeSource {
  const RecipeSource(this.fileName, this.json);

  /// File name without directory, e.g. `mohinga.json`.
  final String fileName;
  final Map<String, dynamic> json;
}

bool _hasText(Object? v) => v is String && v.trim().isNotEmpty;

bool _textOk(Object? v) => v is Map && _hasText(v['en']) && _hasText(v['my']);

List<ContentIssue> validateCategories(List<Map<String, dynamic>> categories) {
  final issues = <ContentIssue>[];
  final seen = <String>{};
  for (final c in categories) {
    final id = c['id'];
    if (!_hasText(id) || !_idPattern.hasMatch(id as String)) {
      issues.add(ContentIssue('categories', 'invalid category id "$id"'));
      continue;
    }
    if (!seen.add(id)) {
      issues.add(ContentIssue('categories', 'duplicate category id "$id"'));
    }
    if (!_textOk(c['name'])) {
      issues.add(ContentIssue('category $id', 'name.en and name.my required'));
    }
  }
  return issues;
}

/// Validates recipes against [categoryIds]. [imageExists] receives a file name
/// relative to content/images/.
List<ContentIssue> validateRecipes(
  List<RecipeSource> recipes, {
  required Set<String> categoryIds,
  required bool Function(String imageFile) imageExists,
}) {
  final issues = <ContentIssue>[];
  final seenIds = <String>{};
  for (final source in recipes) {
    final r = source.json;
    final id = r['id'];
    final label = _hasText(id) ? id as String : source.fileName;
    void add(String message) => issues.add(ContentIssue(label, message));

    if (!_hasText(id) || !_idPattern.hasMatch(id as String)) {
      add('id is required and must be lowercase-kebab-case');
    } else {
      if (!seenIds.add(id)) add('duplicate recipe id');
      if (source.fileName != '$id.json') {
        add('file name must match id ($id.json)');
      }
    }
    final categoryId = r['categoryId'];
    if (!_hasText(categoryId)) {
      add('categoryId is required');
    } else if (!categoryIds.contains(categoryId)) {
      add('unknown categoryId "$categoryId"');
    }
    if (!_textOk(r['name'])) add('name.en and name.my are required');
    if (!_textOk(r['description'])) {
      add('description.en and description.my are required');
    }

    final difficulty = r['difficulty'];
    if (difficulty != null && !_difficulties.contains(difficulty)) {
      add('invalid difficulty "$difficulty"');
    }
    for (final key in ['prepMinutes', 'cookMinutes']) {
      final v = r[key];
      if (v != null && (v is! int || v < 0)) {
        add('$key must be a non-negative integer');
      }
    }
    final servings = r['servings'];
    if (servings != null && (servings is! int || servings < 1)) {
      add('servings must be a positive integer');
    }
    final tags = r['tags'];
    if (tags != null && (tags is! List || tags.any((t) => !_hasText(t)))) {
      add('tags must be a list of non-empty strings');
    }

    final image = r['image'];
    if (image != null) {
      if (!_hasText(image)) {
        add('image must be a file name or null');
      } else if (!imageExists(image as String)) {
        add('image "$image" not found in content/images/');
      }
    }

    final ingredients = r['ingredients'] as List? ?? const [];
    for (var i = 0; i < ingredients.length; i++) {
      final ing = ingredients[i];
      if (ing is! Map) {
        add('ingredient #${i + 1} is not an object');
        continue;
      }
      if (!_textOk(ing['name'])) {
        add('ingredient #${i + 1} needs name.en and name.my');
      }
      final q = ing['quantity'];
      if (q != null) {
        if (q is! num || q <= 0) {
          add('ingredient #${i + 1} quantity must be a positive number');
        } else if (!_hasText(ing['unit'])) {
          add('ingredient #${i + 1} has a quantity but no unit');
        }
      }
      final state = ing['state'];
      if (state != null && !_ingredientStates.contains(state)) {
        add(
          'ingredient #${i + 1} state must be one of '
          '${_ingredientStates.join(', ')}',
        );
      }
    }

    final steps = r['steps'] as List? ?? const [];
    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      if (step is! Map) {
        add('step #${i + 1} is not an object');
        continue;
      }
      if (step['stepNumber'] != i + 1) {
        add('step #${i + 1} must have stepNumber ${i + 1} (consecutive order)');
      }
      if (!_textOk(step['instruction'])) {
        add('step #${i + 1} needs instruction.en and instruction.my');
      }
      final stepImage = step['image'];
      if (stepImage is String && !imageExists(stepImage)) {
        add('step #${i + 1} image "$stepImage" not found');
      }
    }
    for (final tip in r['tips'] as List? ?? const []) {
      if (!_textOk(tip)) add('every tip needs en and my text');
    }

    final nutrition = r['nutrition'];
    if (nutrition != null) {
      if (nutrition is! Map) {
        add('nutrition must be an object');
      } else {
        final kcal = nutrition['caloriesPerServing'];
        if (kcal is! num || kcal <= 0 || kcal > 5000) {
          add('nutrition.caloriesPerServing must be a number from 1 to 5000');
        }
        final basis = nutrition['basis'];
        if (basis != null && !_hasText(basis)) {
          add('nutrition.basis must be a non-empty string');
        }
      }
    }
  }
  return issues;
}
