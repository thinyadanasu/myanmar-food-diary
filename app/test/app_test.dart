import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myanmar_food_diary/features/favourites/data/shared_preferences_favourite_repository.dart';
import 'package:myanmar_food_diary/features/recipes/data/asset_recipe_repository.dart';

import 'support/pump_app.dart';

void main() {
  testWidgets('bundled content has ten recipes', (tester) async {
    final catalog = await tester.runAsync(AssetRecipeRepository().load);
    expect(catalog!.recipes, hasLength(10));
    expect(catalog.categories, isNotEmpty);
  });

  testWidgets('home shows recipe data', (tester) async {
    await pumpApp(tester);
    expect(find.text('Mohinga'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switches to Myanmar and uses the new Favourites label', (
    tester,
  ) async {
    await pumpApp(tester);
    await tapText(tester, 'မြန်မာ');
    expect(find.text('အမျိုးအစားများ'), findsOneWidget);
    expect(find.text('မုန့်ဟင်းခါး'), findsOneWidget);
    expect(find.text('အကြိုက်ဆုံး'), findsOneWidget);
    expect(find.text('သိမ်းထား'), findsNothing);
  });

  testWidgets('bottom navigation switches tabs', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Favourites');
    expect(
      find.text('Recipes you favourite will appear here.'),
      findsOneWidget,
    );
    await tapText(tester, 'Settings');
    expect(find.text('Settings are coming soon.'), findsOneWidget);
    await tapText(tester, 'Recipes');
    expect(find.text('All'), findsOneWidget);
  });

  testWidgets('category tile opens a filtered recipe list', (tester) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.text('Desserts'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Desserts');
    expect(find.text('Mont Lone Yay Paw'), findsOneWidget);
    expect(find.text('Mohinga'), findsNothing);
  });

  testWidgets('recipe search matches Myanmar text', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Recipes');
    await tester.enterText(find.byType(TextField), 'လက်ဖက်');
    await tester.pumpAndSettle();
    expect(find.text('Tea Leaf Salad'), findsOneWidget);
    expect(find.text('Mohinga'), findsNothing);
  });

  testWidgets('favourite persists, shows on Favourites tab and in storage', (
    tester,
  ) async {
    final prefs = await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsWidgets);
    expect(
      prefs.getStringList(SharedPreferencesFavouriteRepository.storageKey),
      ['mohinga'],
    );
    await tapText(tester, 'Favourites');
    expect(find.text('Mohinga'), findsOneWidget);
  });

  testWidgets('stored favourites are restored on launch', (tester) async {
    await pumpApp(
      tester,
      storage: {
        SharedPreferencesFavouriteRepository.storageKey: ['prawn-curry'],
      },
    );
    await tapText(tester, 'Favourites');
    expect(find.text('Prawn Curry'), findsOneWidget);
    expect(find.text('Mohinga'), findsNothing);
  });
}
