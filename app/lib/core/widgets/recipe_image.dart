import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Shows a recipe photo, falling back to a placeholder when the asset is
/// missing or no image is configured.
class RecipeImage extends StatelessWidget {
  const RecipeImage({super.key, this.asset, this.iconSize = 36});

  final String? asset;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: AppColors.oliveLight,
      child: Center(
        child: Icon(Icons.restaurant, size: iconSize, color: AppColors.olive),
      ),
    );
    if (asset == null) return placeholder;
    return Image.asset(
      asset!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
