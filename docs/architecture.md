# Myanmar Food Diary – Architecture

## 1. System overview

![System overview](design/system-overview.png)

A content publisher commits to a GitHub monorepo (`app/`, `content/`, `infrastructure/`). GitHub Actions builds, validates and deploys: the Flutter app goes to the App Store / Google Play, recipe JSON and photos go to Amazon S3 behind CloudFront. The mobile app reads content over HTTPS and keeps SQLite, an image cache and settings locally.

## 2. App layers

![App layers](design/app-layers.png)

- **Presentation** – Home, Categories, Recipe List, Recipe Details, Search, Favourites, Cooking Mode, Settings. Widgets, screens, Riverpod providers.
- **Domain** – Recipe, Category, Ingredient, CookingStep; repository interfaces; business rules.
- **Data** – Asset, Remote and Cached repositories backed by local assets (JSON/images), CloudFront and SQLite.
- **Shared** – theme, localization, utilities, error handling.

## 3. AWS infrastructure

![AWS infrastructure](design/aws-infrastructure.png)

GitHub Actions assumes an IAM deployment role via OIDC and publishes to a private S3 bucket (manifest, recipes, images). CloudFront is the public HTTPS endpoint and reads the bucket through Origin Access Control. AWS Budgets and CloudWatch provide cost and monitoring.

## 4. Data model

![Data model](design/data-model.png)

- Category 1—N Recipe
- Recipe 1—N Ingredient, Recipe 1—N CookingStep
- Favourite (local) references a Recipe; fields: recipeId, createdAt, optional collectionId.
- All user-facing text is bilingual (`en`, `my`).

## 5. Target repository layout

```
myanmar-food-diary/
├── app/        lib/{app,core,features,l10n}, assets, android, ios, test, pubspec.yaml
├── content/    manifest.json, categories.json, recipes/, images/, schemas/
├── infrastructure/   main.tf, s3.tf, cloudfront.tf, iam.tf, variables.tf, outputs.tf
├── docs/       architecture.md, design/
└── .github/    copilot-instructions.md, workflows/{app-ci,app-release,content-cd,infrastructure-cd}.yml
```

`lib/features/` target: home, categories, recipes, search, favourites, cooking, content_sync, settings. `lib/core/`: network, storage, widgets, utils.

## 6. Implementation status

**Phase 1–2 (local app).** Layout under `app/lib/`: `app/` (app, router, shell, theme), `core/` (widgets, utils), `features/` (`home`, `recipes`, `categories`, `search`, `favourites`, `settings`; `cooking`, `content_sync` are placeholders).

- **Content:** `content/` is the single source of truth (`categories.json`, `recipes/<id>.json`, `images/`, `schemas/`). `dart run tool/sync_content.dart` validates it and generates the git-ignored bundle `app/assets/content/`. See `content/README.md`.
- **Domain:** Recipe, Category, Ingredient, CookingStep, LocalizedText; `RecipeRepository` and `FavouriteRepository` interfaces. Validation lives in `recipe_validator.dart`.
- **Data:** `AssetRecipeRepository` (manifest-based) and `SharedPreferencesFavouriteRepository`.
- **Screens:** Home, Recipes (search and category filter), Recipe details (servings scaling, ingredient checklist, steps, tips), Favourites, Settings placeholder.

**Not yet built:** Remote and Cached repositories, SQLite (a `Favourite` model with `createdAt`/`collectionId` arrives with it), cooking mode, `infrastructure/`, GitHub workflows.
