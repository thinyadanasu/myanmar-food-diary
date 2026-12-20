/// English and Myanmar text. Falls back to English when Myanmar is missing.
class LocalizedText {
  const LocalizedText({required this.en, required this.my});

  const LocalizedText.empty() : en = '', my = '';

  factory LocalizedText.fromJson(Object? json) {
    if (json is! Map) return const LocalizedText.empty();
    return LocalizedText(
      en: (json['en'] as String? ?? '').trim(),
      my: (json['my'] as String? ?? '').trim(),
    );
  }

  final String en;
  final String my;

  bool get isEmpty => en.isEmpty && my.isEmpty;

  String resolve(String languageCode) =>
      languageCode == 'my' && my.isNotEmpty ? my : en;

  /// True when [query] (already lower-cased) matches either language.
  bool matches(String query) =>
      en.toLowerCase().contains(query) || my.toLowerCase().contains(query);
}
