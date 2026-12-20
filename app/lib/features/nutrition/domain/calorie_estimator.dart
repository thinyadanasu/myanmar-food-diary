import '../../recipes/domain/recipe.dart';

/// One row of content/nutrition/ingredient-energy.json.
const energySourceTypes = {
  'usda',
  'regional_database',
  'product_label',
  'proxy',
  'definition',
};

class EnergyEntry {
  const EnergyEntry({
    this.kcalPer100g,
    this.gramsPerUnit = const {},
    this.proxy = false,
    this.excludeReason,
    this.description,
    this.sourceType,
    this.sourceId,
    this.sourceUrl,
  });

  factory EnergyEntry.fromJson(Map<String, dynamic> json) => EnergyEntry(
    kcalPer100g: (json['kcal100'] as num?)?.toDouble(),
    gramsPerUnit: {
      for (final e in (json['grams'] as Map? ?? const {}).entries)
        e.key as String: (e.value as num).toDouble(),
    },
    proxy: json['proxy'] == true,
    excludeReason: json['exclude'] == true
        ? (json['reason'] as String? ?? 'excluded')
        : null,
    description: json['description'] as String?,
    sourceType: json['sourceType'] as String?,
    sourceId: json['sourceId'] as String?,
    sourceUrl: json['sourceUrl'] as String?,
  );

  final double? kcalPer100g;
  final Map<String, double> gramsPerUnit;
  final bool proxy;
  final String? excludeReason;

  /// The food as named in the source.
  final String? description;

  /// One of [energySourceTypes].
  final String? sourceType;
  final String? sourceId;
  final String? sourceUrl;

  bool get isExcluded => excludeReason != null;
}

class EnergyReference {
  const EnergyReference(this.entries);

  factory EnergyReference.fromJson(Map<String, dynamic> json) =>
      EnergyReference({
        for (final e in (json['ingredients'] as Map).entries)
          e.key as String: EnergyEntry.fromJson(
            e.value as Map<String, dynamic>,
          ),
      });

  final Map<String, EnergyEntry> entries;

  /// 'Name:state' is preferred over 'Name' when the ingredient has a state.
  EnergyEntry? lookup(String name, String? state) =>
      (state == null ? null : entries['$name:$state']) ?? entries[name];

  /// Problems that would make the reference unreliable: every entry must
  /// declare a known source type, and sourced values need a source URL.
  List<String> validate() {
    final issues = <String>[];
    for (final e in entries.entries) {
      final entry = e.value;
      if (entry.isExcluded) continue;
      final type = entry.sourceType;
      if (type == null || !energySourceTypes.contains(type)) {
        issues.add('${e.key}: sourceType must be one of $energySourceTypes');
        continue;
      }
      if (entry.kcalPer100g == null || entry.kcalPer100g! < 0) {
        issues.add('${e.key}: kcal100 must be a non-negative number');
      }
      if (type != 'definition' && (entry.sourceUrl ?? '').isEmpty) {
        issues.add('${e.key}: sourceUrl is required for $type entries');
      }
      if (type == 'proxy' && !entry.proxy) {
        issues.add('${e.key}: proxy sources must set proxy=true');
      }
    }
    return issues;
  }
}

class CalorieEstimate {
  const CalorieEstimate({
    required this.totalKcal,
    required this.servings,
    required this.proxies,
    required this.otherSources,
    required this.exclusions,
    required this.unresolved,
  });

  final double totalKcal;
  final int servings;
  final List<String> proxies;

  /// Non-USDA sources used (regional databases, product labels).
  final List<String> otherSources;
  final List<String> exclusions;

  /// Why no estimate can be made; empty when the estimate is complete.
  final List<String> unresolved;

  bool get isComplete => unresolved.isEmpty;

  double get kcalPerServing => totalKcal / servings;

  /// Per-serving energy rounded to the nearest 5 kcal to avoid false precision.
  int get roundedKcalPerServing => (kcalPerServing / 5).round() * 5;

  String get basis {
    final parts = [
      'Estimated from USDA FoodData Central (SR Legacy) and other documented sources, using the recipe quantities and original serving size.',
      if (otherSources.isNotEmpty) 'Other sources: ${otherSources.join('; ')}.',
      if (proxies.isNotEmpty)
        'Closest-match data used for: ${proxies.join('; ')}.',
      if (exclusions.isNotEmpty) 'Not counted: ${exclusions.join('; ')}.',
    ];
    return parts.join(' ');
  }
}

/// Estimates recipe energy from [reference]. A recipe is only estimated when
/// every ingredient resolves to a weight in grams or is explicitly excluded;
/// otherwise [CalorieEstimate.unresolved] says what is missing.
CalorieEstimate estimateCalories(Recipe recipe, EnergyReference reference) {
  final unresolved = <String>[];
  final proxies = <String>[];
  final otherSources = <String>[];
  final exclusions = <String>[];
  var total = 0.0;

  final servings = recipe.servings;
  if (servings == null || servings < 1) unresolved.add('servings missing');

  for (final ing in recipe.ingredients) {
    final name = ing.name.en;
    final entry = reference.lookup(name, ing.state);
    if (entry == null) {
      unresolved.add(
        ing.state == null
            ? '$name: no data (or state not specified)'
            : '$name (${ing.state}): no data',
      );
      continue;
    }
    if (entry.isExcluded) {
      exclusions.add('$name (${entry.excludeReason})');
      continue;
    }
    final kcal100 = entry.kcalPer100g;
    final quantity = ing.quantity;
    if (kcal100 == null) {
      unresolved.add('$name: no energy value');
      continue;
    }
    if (kcal100 == 0) continue;
    if (quantity == null) {
      unresolved.add('$name: no quantity');
      continue;
    }
    final unit = ing.unit ?? '';
    final gramsPerUnit = unit == 'g' ? 1.0 : entry.gramsPerUnit[unit];
    if (gramsPerUnit == null) {
      unresolved.add('$name: no gram weight for unit "$unit"');
      continue;
    }
    total += quantity * gramsPerUnit * kcal100 / 100;
    if (entry.proxy) {
      proxies.add('$name (${entry.description ?? entry.sourceId})');
    } else if (entry.sourceType == 'regional_database' ||
        entry.sourceType == 'product_label') {
      otherSources.add('$name (${entry.sourceType}: ${entry.sourceId})');
    }
  }

  return CalorieEstimate(
    totalKcal: total,
    servings: servings ?? 1,
    proxies: proxies,
    otherSources: otherSources,
    exclusions: exclusions,
    unresolved: unresolved,
  );
}
