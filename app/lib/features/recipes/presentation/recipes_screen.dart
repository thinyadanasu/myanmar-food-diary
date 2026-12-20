import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/recipe_grid.dart';
import '../../../core/widgets/recipe_search_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../../favourites/presentation/favourites_providers.dart';
import '../../search/domain/recipe_search.dart';
import '../../settings/presentation/settings_providers.dart';
import 'recipe_providers.dart';

class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key, this.initialQuery, this.initialCategoryId});

  final String? initialQuery;
  final String? initialCategoryId;

  @override
  ConsumerState<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState<RecipesScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );
  late String _query = widget.initialQuery ?? '';
  late String? _categoryId = widget.initialCategoryId;

  @override
  void didUpdateWidget(RecipesScreen old) {
    super.didUpdateWidget(old);
    // Home can navigate here again with a different query or category.
    if (old.initialQuery != widget.initialQuery ||
        old.initialCategoryId != widget.initialCategoryId) {
      _controller.text = widget.initialQuery ?? '';
      _query = widget.initialQuery ?? '';
      _categoryId = widget.initialCategoryId;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = ref.watch(localeProvider).languageCode;
    final catalog = ref.watch(recipeCatalogProvider);
    final favourites = ref.watch(favouriteIdsProvider);

    return SafeArea(
      child: Column(
        children: [
          const AppHeader(),
          Padding(
            padding: AppSpacing.screenPadding,
            child: RecipeSearchBar(
              controller: _controller,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          catalog.when(
            loading: () => const Expanded(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) =>
                Expanded(child: Center(child: Text(l10n.loadError))),
            data: (data) {
              final results = filterRecipes(
                data.recipes,
                query: _query,
                categoryId: _categoryId,
              );
              return Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 56,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        children: [
                          _CategoryChip(
                            label: l10n.allCategories,
                            selected: _categoryId == null,
                            onSelected: () =>
                                setState(() => _categoryId = null),
                          ),
                          for (final c in data.categories)
                            _CategoryChip(
                              label: c.localizedName(lang),
                              selected: _categoryId == c.id,
                              onSelected: () =>
                                  setState(() => _categoryId = c.id),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: results.isEmpty
                          ? Center(
                              child: Text(
                                l10n.noResults,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.inkMuted),
                              ),
                            )
                          : RecipeGrid(
                              recipes: results,
                              languageCode: lang,
                              favouriteIds: favourites,
                              onFavourite: ref
                                  .read(favouritesProvider.notifier)
                                  .toggle,
                              onTap: (r) => context.push('/recipe/${r.id}'),
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
        showCheckmark: false,
        labelStyle: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: selected ? Colors.white : AppColors.ink),
        selectedColor: AppColors.olive,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.outline),
      ),
    );
  }
}
