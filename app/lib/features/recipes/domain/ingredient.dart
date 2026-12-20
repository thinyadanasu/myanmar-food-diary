import '../../../core/utils/localized_text.dart';

class Ingredient {
  const Ingredient({required this.name, this.quantity, this.unit, this.state});

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
    name: LocalizedText.fromJson(json['name']),
    quantity: (json['quantity'] as num?)?.toDouble(),
    unit: json['unit'] as String?,
    state: json['state'] as String?,
  );

  final LocalizedText name;
  final double? quantity;
  final String? unit;

  /// Form the quantity refers to: raw, cooked, dried or prepared. Used for
  /// nutrition estimates; not shown in the app.
  final String? state;

  /// Quantity scaled from [baseServings] to [servings]; null when unquantified.
  double? scaledQuantity(int baseServings, int servings) {
    final q = quantity;
    if (q == null || baseServings <= 0) return q;
    return q * servings / baseServings;
  }

  /// e.g. "1½ cups"; falls back to just the name's quantity text pieces.
  String quantityLabel(int baseServings, int servings) {
    final q = scaledQuantity(baseServings, servings);
    if (q == null) return unit ?? '';
    return [formatQuantity(q), if (unit != null) unit].join(' ');
  }
}

String formatQuantity(double value) {
  final fractions = {0.25: '¼', 0.5: '½', 0.75: '¾'};
  final whole = value.floor();
  final fraction = value - whole;
  for (final e in fractions.entries) {
    if ((fraction - e.key).abs() < 0.01) {
      return whole == 0 ? e.value : '$whole${e.value}';
    }
  }
  final rounded = double.parse(value.toStringAsFixed(2));
  return rounded == rounded.roundToDouble()
      ? rounded.round().toString()
      : rounded.toString();
}
