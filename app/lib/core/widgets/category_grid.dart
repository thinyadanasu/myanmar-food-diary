import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_spacing.dart';
import '../../features/categories/domain/category.dart';
import 'category_tile.dart';

class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    required this.languageCode,
    this.onSelected,
  });

  final List<Category> categories;
  final String languageCode;
  final ValueChanged<Category>? onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 6 : 3;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          childAspectRatio: 1.0,
          children: [
            for (final c in categories)
              CategoryTile(
                label: c.localizedName(languageCode),
                iconName: c.icon,
                onTap: onSelected == null ? null : () => onSelected!(c),
              ),
          ],
        );
      },
    );
  }
}
