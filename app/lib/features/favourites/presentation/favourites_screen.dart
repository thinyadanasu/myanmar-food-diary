import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/recipe_grid.dart';
import '../../../l10n/app_localizations.dart';
import '../../recipes/presentation/recipe_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import 'favourites_providers.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = ref.watch(localeProvider).languageCode;
    final ids = ref.watch(favouritesProvider);
    final catalog = ref.watch(recipeCatalogProvider);

    return SafeArea(
      child: Column(
        children: [
          const AppHeader(),
          Expanded(
            child: catalog.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(child: Text(l10n.loadError)),
              data: (data) {
                // Unknown IDs (e.g. a recipe removed from content) are skipped.
                final recipes = [for (final id in ids) ?data.byId(id)];
                if (recipes.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.favorite_border,
                            size: 48,
                            color: AppColors.olive,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.favouritesEmpty,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return RecipeGrid(
                  recipes: recipes,
                  languageCode: lang,
                  favouriteIds: ids.toSet(),
                  onFavourite: ref.read(favouritesProvider.notifier).toggle,
                  onTap: (r) => context.push('/recipe/${r.id}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
