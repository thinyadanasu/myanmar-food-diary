import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/favourite_button.dart';
import '../../../core/widgets/recipe_image.dart';
import '../../../l10n/app_localizations.dart';
import '../../favourites/presentation/favourites_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/recipe.dart';
import 'recipe_providers.dart';

class RecipeDetailScreen extends ConsumerStatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  int? _servings;
  final _checked = <int>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.watch(recipeCatalogProvider);
    final recipe = catalog.asData?.value.byId(widget.recipeId);

    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(leading: _BackButton(label: l10n.back)),
        body: Center(
          child: catalog.isLoading
              ? const CircularProgressIndicator()
              : Text(
                  catalog.hasError ? l10n.loadError : l10n.recipeNotFound,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
        ),
      );
    }

    final lang = ref.watch(localeProvider).languageCode;
    final isFavourite = ref.watch(favouriteIdsProvider).contains(recipe.id);
    final baseServings = recipe.servings;
    final servings = _servings ?? baseServings;
    final text = Theme.of(context).textTheme;
    final otherName = lang == 'my' ? recipe.name.en : recipe.name.my;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.lg,
        ),
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RecipeImage(asset: recipe.image, iconSize: 64),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _BackButton(label: l10n.back),
                        FavouriteButton(
                          isFavourite: isFavourite,
                          onPressed: () => ref
                              .read(favouritesProvider.notifier)
                              .toggle(recipe.id),
                        ),
                      ],
                    ),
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
                Text(recipe.localizedName(lang), style: text.headlineMedium),
                if (otherName.isNotEmpty &&
                    otherName != recipe.localizedName(lang))
                  Text(
                    otherName,
                    style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
                  ),
                const SizedBox(height: AppSpacing.md),
                if (recipe.description.resolve(lang).isNotEmpty)
                  Text(
                    recipe.localizedDescription(lang),
                    style: text.bodyLarge,
                  ),
                const SizedBox(height: AppSpacing.md),
                _InfoRow(recipe: recipe, languageCode: lang),
                const SizedBox(height: AppSpacing.lg),
                _Section(
                  title: l10n.ingredientsTitle,
                  trailing: baseServings == null || recipe.ingredients.isEmpty
                      ? null
                      : _ServingsStepper(
                          servings: servings!,
                          onChanged: (v) => setState(() => _servings = v),
                        ),
                  child: recipe.ingredients.isEmpty
                      ? _Empty(message: l10n.noIngredients)
                      : Column(
                          children: [
                            for (final (i, ing) in recipe.ingredients.indexed)
                              CheckboxListTile(
                                value: _checked.contains(i),
                                onChanged: (v) => setState(
                                  () => v == true
                                      ? _checked.add(i)
                                      : _checked.remove(i),
                                ),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                contentPadding: EdgeInsets.zero,
                                activeColor: AppColors.olive,
                                checkColor: Colors.white,
                                side: const BorderSide(
                                  color: AppColors.olive,
                                  width: 1.2,
                                ),
                                checkboxShape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                title: Text(
                                  ing.name.resolve(lang),
                                  style: text.bodyMedium,
                                ),
                                secondary: Text(
                                  ing.quantityLabel(
                                    baseServings ?? 1,
                                    servings ?? baseServings ?? 1,
                                  ),
                                  style: text.bodyMedium?.copyWith(
                                    color: AppColors.inkMuted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Section(
                  title: l10n.instructionsTitle,
                  child: recipe.steps.isEmpty
                      ? _Empty(message: l10n.noSteps)
                      : Column(
                          children: [
                            for (final step in recipe.steps)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor: AppColors.oliveLight,
                                      child: Text(
                                        '${step.stepNumber}',
                                        style: text.labelMedium?.copyWith(
                                          color: AppColors.oliveDark,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm + 4),
                                    Expanded(
                                      child: Text(
                                        step.instruction.resolve(lang),
                                        style: text.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
                if (recipe.tips.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _Section(
                    title: l10n.tipsTitle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final tip in recipe.tips)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline,
                                  size: 18,
                                  color: AppColors.accent,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    tip.resolve(lang),
                                    style: text.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      style: IconButton.styleFrom(backgroundColor: AppColors.surface),
      icon: const Icon(Icons.arrow_back, color: AppColors.ink, size: 20),
      onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.recipe, required this.languageCode});

  final Recipe recipe;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final difficulty = switch (recipe.difficulty) {
      Difficulty.easy => l10n.difficultyEasy,
      Difficulty.medium => l10n.difficultyMedium,
      Difficulty.hard => l10n.difficultyHard,
      null => null,
    };
    final items = <(IconData, String, String, String?)>[
      if (recipe.prepMinutes != null)
        (
          Icons.timer_outlined,
          l10n.prepTime,
          l10n.minutesShort(recipe.prepMinutes!),
          null,
        ),
      if (recipe.cookMinutes != null)
        (
          Icons.schedule,
          l10n.cookTime,
          l10n.minutesShort(recipe.cookMinutes!),
          null,
        ),
      if (recipe.servings != null)
        (
          Icons.people_outline,
          l10n.servingsLabel,
          l10n.servingsCount(recipe.servings!),
          null,
        ),
      if (recipe.nutrition != null)
        (
          Icons.local_fire_department_outlined,
          l10n.caloriesLabel,
          l10n.kcalValue(recipe.nutrition!.caloriesPerServing.round()),
          l10n.perServing,
        ),
      if (difficulty != null)
        (Icons.signal_cellular_alt, l10n.difficultyLabel, difficulty, null),
      if (recipe.region != null)
        (Icons.place_outlined, l10n.regionLabel, recipe.region!, null),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (icon, label, value, caption) in items)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 4,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 18, color: AppColors.olive),
                    const SizedBox(width: AppSpacing.sm),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: text.labelSmall?.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                        Text(value, style: text.labelLarge),
                        if (caption != null)
                          Text(
                            caption,
                            style: text.labelSmall?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (recipe.nutrition != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.nutritionEstimateNote,
            style: text.labelSmall?.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Text(
    message,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: AppColors.inkMuted),
  );
}

class _ServingsStepper extends StatelessWidget {
  const _ServingsStepper({required this.servings, required this.onChanged});

  final int servings;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.decreaseServings,
          onPressed: servings > 1 ? () => onChanged(servings - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text(
          l10n.servingsCount(servings),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        IconButton(
          tooltip: l10n.increaseServings,
          onPressed: servings < 99 ? () => onChanged(servings + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
