import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myanmar_food_diary/features/favourites/data/shared_preferences_favourite_repository.dart';

import 'support/fixtures.dart';
import 'support/pump_app.dart';

Future<void> openRecipe(WidgetTester tester, String name) async {
  await tester.scrollUntilVisible(
    find.text(name),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  // Keep the card clear of the bottom navigation bar before tapping.
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -150));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders all available recipe information', (tester) async {
    await pumpApp(tester, catalog: fixtureCatalog());
    await openRecipe(tester, 'Test Soup');

    expect(find.text('Test Soup'), findsOneWidget);
    expect(find.text('စမ်းသပ်ဟင်းချို'), findsOneWidget);
    expect(find.text('A fixture soup.'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
    expect(find.text('20 min'), findsOneWidget);
    expect(find.text('2 servings'), findsWidgets);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Calories'), findsOneWidget);
    expect(find.text('250 kcal'), findsOneWidget);
    expect(find.text('Per serving'), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department_outlined), findsOneWidget);
    expect(find.textContaining('estimates'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('1½ cups'), findsOneWidget);
    expect(find.text('Boil water.'), findsOneWidget);
    expect(find.text('Simmer.'), findsOneWidget);
    expect(find.text('Taste first.'), findsOneWidget);
    expect(find.text('Start cooking'), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
    // The recipe's photo file does not exist; the placeholder is used.
    expect(tester.takeException(), isNull);
  });

  testWidgets('serving adjustment scales ingredient quantities', (
    tester,
  ) async {
    await pumpApp(tester, catalog: fixtureCatalog());
    await openRecipe(tester, 'Test Soup');
    await tester.tap(find.byTooltip('More servings'));
    await tester.pump();
    expect(find.text('2¼ cups'), findsOneWidget);
    await tester.tap(find.byTooltip('More servings'));
    await tester.pump();
    expect(find.text('3 cups'), findsOneWidget);
    expect(find.text('4 servings'), findsOneWidget);
    // Calories are per serving, so they do not change with the serving count.
    expect(find.text('250 kcal'), findsOneWidget);
  });

  testWidgets('calorie card is hidden without nutrition data', (tester) async {
    await pumpApp(tester, catalog: fixtureCatalog());
    await openRecipe(tester, 'Bare Noodles');
    expect(find.text('Calories'), findsNothing);
    expect(find.text('Per serving'), findsNothing);
    expect(find.textContaining('estimates'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('calorie labels are localized in Myanmar', (tester) async {
    await pumpApp(tester, catalog: fixtureCatalog());
    await tapText(tester, 'မြန်မာ');
    await openRecipe(tester, 'စမ်းသပ်ဟင်းချို');
    expect(find.text('ကယ်လိုရီ'), findsOneWidget);
    expect(find.text('တစ်ပွဲစာ'), findsOneWidget);
  });

  testWidgets('ingredients can be checked off', (tester) async {
    await pumpApp(tester, catalog: fixtureCatalog());
    await openRecipe(tester, 'Test Soup');
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);
  });

  testWidgets('missing ingredients and steps are handled gracefully', (
    tester,
  ) async {
    await pumpApp(tester, catalog: fixtureCatalog());
    await openRecipe(tester, 'Bare Noodles');
    await tester.scrollUntilVisible(
      find.text('Cooking steps have not been added yet.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ingredients have not been added yet.'), findsOneWidget);
    expect(find.text('Cooking steps have not been added yet.'), findsOneWidget);
    expect(find.text('Cooking tips'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('favourite button on the details screen persists', (
    tester,
  ) async {
    final prefs = await pumpApp(tester, catalog: fixtureCatalog());
    await openRecipe(tester, 'Test Soup');
    await tester.tap(find.byTooltip('Save recipe'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
    expect(
      prefs.getStringList(SharedPreferencesFavouriteRepository.storageKey),
      ['test-soup'],
    );
  });

  testWidgets('details follow the selected language', (tester) async {
    await pumpApp(tester, catalog: fixtureCatalog());
    await tapText(tester, 'မြန်မာ');
    await openRecipe(tester, 'စမ်းသပ်ဟင်းချို');
    expect(find.text('ပါဝင်ပစ္စည်းများ'), findsOneWidget);
    expect(find.text('ရေပြုတ်ပါ။'), findsOneWidget);
  });
}
