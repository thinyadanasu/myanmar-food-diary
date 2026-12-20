import '../../../core/utils/localized_text.dart';
import 'cooking_step.dart';
import 'ingredient.dart';
import 'nutrition.dart';

enum Difficulty { easy, medium, hard }

/// Where bundled recipe images live; see content/README.md.
const bundledImageDir = 'assets/content/images/';

class Recipe {
  const Recipe({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    this.prepMinutes,
    this.cookMinutes,
    this.servings,
    this.difficulty,
    this.region,
    this.tags = const [],
    this.ingredients = const [],
    this.steps = const [],
    this.tips = const [],
    this.nutrition,
    this.featured = false,
    this.imageFile,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final steps = [
      for (final s in json['steps'] as List? ?? const [])
        CookingStep.fromJson(s as Map<String, dynamic>),
    ]..sort((a, b) => a.stepNumber.compareTo(b.stepNumber));
    return Recipe(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      name: LocalizedText.fromJson(json['name']),
      description: LocalizedText.fromJson(json['description']),
      prepMinutes: json['prepMinutes'] as int?,
      cookMinutes: json['cookMinutes'] as int?,
      servings: json['servings'] as int?,
      difficulty: Difficulty.values
          .where((d) => d.name == json['difficulty'])
          .firstOrNull,
      region: json['region'] as String?,
      tags: [for (final t in json['tags'] as List? ?? const []) t as String],
      ingredients: [
        for (final i in json['ingredients'] as List? ?? const [])
          Ingredient.fromJson(i as Map<String, dynamic>),
      ],
      steps: steps,
      nutrition: Nutrition.fromJson(json['nutrition']),
      tips: [
        for (final t in json['tips'] as List? ?? const [])
          LocalizedText.fromJson(t),
      ],
      featured: json['featured'] as bool? ?? false,
      imageFile: json['image'] as String?,
    );
  }

  final String id;
  final String categoryId;
  final LocalizedText name;
  final LocalizedText description;
  final int? prepMinutes;
  final int? cookMinutes;
  final int? servings;
  final Difficulty? difficulty;
  final String? region;
  final List<String> tags;
  final List<Ingredient> ingredients;
  final List<CookingStep> steps;
  final List<LocalizedText> tips;
  final Nutrition? nutrition;
  final bool featured;
  final String? imageFile;

  /// Bundled asset path, or null when the recipe has no photograph.
  String? get image => imageFile == null ? null : '$bundledImageDir$imageFile';

  /// Null when neither preparation nor cooking time is known.
  int? get totalMinutes => prepMinutes == null && cookMinutes == null
      ? null
      : (prepMinutes ?? 0) + (cookMinutes ?? 0);

  String get nameEn => name.en;
  String get nameMy => name.my;

  String localizedName(String languageCode) => name.resolve(languageCode);
  String localizedDescription(String languageCode) =>
      description.resolve(languageCode);
}
