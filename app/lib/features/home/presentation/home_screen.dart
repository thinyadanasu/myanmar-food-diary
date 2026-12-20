import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/category_grid.dart';
import '../../../core/widgets/featured_recipe_card.dart';
import '../../../core/widgets/recipe_card.dart';
import '../../../core/widgets/recipe_search_bar.dart';
import '../../../core/widgets/section_header.dart';
import '../../favourites/presentation/favourites_providers.dart';
import '../../recipes/domain/recipe.dart';
import '../../recipes/presentation/recipe_providers.dart';
import '../../settings/presentation/settings_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.watch(recipeCatalogProvider);
    final lang = ref.watch(localeProvider).languageCode;
    final favourites = ref.watch(favouriteIdsProvider);
    final favNotifier = ref.read(favouritesProvider.notifier);

    return SafeArea(
      child: catalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.loadError),
              TextButton(
                onPressed: () => ref.invalidate(recipeCatalogProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
        data: (data) {
          final featured = data.featured;
          final popular = data.recipes
              .where((r) => r.id != featured?.id)
              .toList();
          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: AppHeader()),
              SliverPadding(
                padding: AppSpacing.screenPadding,
                sliver: SliverList.list(
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    RecipeSearchBar(
                      onSubmitted: (q) => context.go(
                        Uri(
                          path: '/recipes',
                          queryParameters: {
                            if (q.trim().isNotEmpty) 'q': q.trim(),
                          },
                        ).toString(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (featured != null)
                      FeaturedRecipeCard(
                        recipe: featured,
                        languageCode: lang,
                        isFavourite: favourites.contains(featured.id),
                        onFavourite: () => favNotifier.toggle(featured.id),
                        onTap: () => context.push('/recipe/${featured.id}'),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    SectionHeader(title: l10n.categoriesTitle),
                    const SizedBox(height: AppSpacing.sm),
                    CategoryGrid(
                      categories: data.categories,
                      languageCode: lang,
                      onSelected: (c) =>
                          context.go('/recipes?category=${c.id}'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SectionHeader(
                      title: l10n.popularTitle,
                      actionLabel: l10n.seeAll,
                      onAction: () => context.go('/recipes'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: _PopularRow(
                  recipes: popular,
                  languageCode: lang,
                  favourites: favourites,
                  onFavourite: favNotifier.toggle,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
            ],
          );
        },
      ),
    );
  }
}

class _PopularRow extends StatelessWidget {
  const _PopularRow({
    required this.recipes,
    required this.languageCode,
    required this.favourites,
    required this.onFavourite,
  });

  final List<Recipe> recipes;
  final String languageCode;
  final Set<String> favourites;
  final ValueChanged<String> onFavourite;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = (width * 0.42).clamp(150.0, 220.0);
    return SizedBox(
      height: cardWidth * 1.25,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screenPadding,
        itemCount: recipes.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm + 4),
        itemBuilder: (_, i) {
          final r = recipes[i];
          return SizedBox(
            width: cardWidth,
            child: RecipeCard(
              recipe: r,
              languageCode: languageCode,
              isFavourite: favourites.contains(r.id),
              onFavourite: () => onFavourite(r.id),
              onTap: () => context.push('/recipe/${r.id}'),
            ),
          );
        },
      ),
    );
  }
}
