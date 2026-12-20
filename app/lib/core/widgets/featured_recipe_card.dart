import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../features/recipes/domain/recipe.dart';
import '../../l10n/app_localizations.dart';
import 'favourite_button.dart';
import 'recipe_image.dart';

class FeaturedRecipeCard extends StatelessWidget {
  const FeaturedRecipeCard({
    super.key,
    required this.recipe,
    required this.languageCode,
    required this.isFavourite,
    required this.onFavourite,
    this.onTap,
  });

  final Recipe recipe;
  final String languageCode;
  final bool isFavourite;
  final VoidCallback onFavourite;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RecipeImage(asset: recipe.image, iconSize: 56),
                  Positioned(
                    top: AppSpacing.sm,
                    right: AppSpacing.sm,
                    child: FavouriteButton(
                      isFavourite: isFavourite,
                      onPressed: onFavourite,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.featuredLabel,
                    style: text.labelMedium?.copyWith(
                      color: AppColors.oliveDark,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    recipe.localizedName(languageCode),
                    style: text.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    recipe.localizedDescription(languageCode),
                    style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (recipe.totalMinutes != null)
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 16,
                          color: AppColors.inkMuted,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          l10n.minutesShort(recipe.totalMinutes!),
                          style: text.labelMedium,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
