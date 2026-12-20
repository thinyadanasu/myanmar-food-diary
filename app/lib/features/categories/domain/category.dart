import '../../../core/utils/localized_text.dart';

class Category {
  const Category({required this.id, required this.name, this.icon = ''});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as String,
    name: LocalizedText.fromJson(json['name']),
    icon: json['icon'] as String? ?? '',
  );

  final String id;
  final LocalizedText name;
  final String icon;

  String localizedName(String languageCode) => name.resolve(languageCode);
}
