# Recipe content

`content/` is the single source of truth for recipe data. The Flutter app never edits it; it bundles a generated copy.

```
content/
├── manifest.json     generated list of recipe files (do not edit by hand)
├── categories.json
├── recipes/<id>.json one file per recipe, file name == recipe id
├── images/           food photographs, referenced by file name
└── schemas/          JSON Schemas (recipe, categories)
```

Also `nutrition/ingredient-energy.json`: the USDA-based energy reference used to estimate calories (not bundled into the app).

## Workflow

From `app/`:

```
dart run tool/sync_content.dart
```

The script validates the content, rewrites `content/manifest.json` and copies the content to `app/assets/content/` (git-ignored, never edit it). Run it before `flutter run` / `flutter test` and after any content change.

## Calories (optional)

A recipe may have `"nutrition": {"caloriesPerServing": 225, "basis": "..."}`: estimated kcal per serving at the recipe's original serving size. Leave it out when it cannot be supported; the app then hides the calorie card.

Values are computed, not typed by hand:

```
dart run tool/estimate_calories.dart          # report only
dart run tool/estimate_calories.dart --write  # store nutrition in fully resolved recipes
```

- Energy comes from `nutrition/ingredient-energy.json`. Each entry has a `sourceType` (`usda`, `regional_database`, `product_label`, `proxy` for a documented substitute, or `definition`), a `sourceId` and a `sourceUrl`, plus `kcal100` (kcal per 100 g) and, for units other than `g`, a gram weight (`grams`). `dart run tool/estimate_calories.dart` refuses to run if an entry has no valid source. When a value could not be re-checked against its source page, the entry's `note` says so.
- Give each ingredient a `state` (`raw`, `cooked`, `dried`, `prepared`) wherever the form changes the energy; entries are looked up as `Name:state`, then `Name`.
- A recipe is skipped, with the reasons printed, if any ingredient has no data, no state where one is needed, or no gram weight. Entries marked `proxy` (closest USDA food) or `exclude` are listed in the stored `basis`.
- Per-serving values are rounded to the nearest 5 kcal. A test fails if stored values no longer match the estimator, so re-run `--write` after changing ingredients or reference data.

## Images

Put the photograph in `content/images/` and set `"image": "mohinga.jpg"`. The validator fails if the file is missing.
