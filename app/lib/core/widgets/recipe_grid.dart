import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_spacing.dart';
import '../../features/recipes/domain/recipe.dart';
import 'recipe_card.dart';

class RecipeGrid extends StatelessWidget {
  const RecipeGrid({
    super.key,
    required this.recipes,
    required this.languageCode,
    required this.favouriteIds,
    required this.onFavourite,
    required this.onTap,
  });

  final List<Recipe> recipes;
  final String languageCode;
  final Set<String> favouriteIds;
  final ValueChanged<String> onFavourite;
  final ValueChanged<Recipe> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.78,
      ),
      itemCount: recipes.length,
      itemBuilder: (_, i) {
        final r = recipes[i];
        return RecipeCard(
          recipe: r,
          languageCode: languageCode,
          isFavourite: favouriteIds.contains(r.id),
          onFavourite: () => onFavourite(r.id),
          onTap: () => onTap(r),
        );
      },
    );
  }
}
