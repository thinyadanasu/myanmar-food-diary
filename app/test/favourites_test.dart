import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myanmar_food_diary/features/favourites/data/shared_preferences_favourite_repository.dart';
import 'package:myanmar_food_diary/features/favourites/presentation/favourites_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> prefs([
  Map<String, Object> initial = const {},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

ProviderContainer container(SharedPreferences p) => ProviderContainer(
  overrides: [sharedPreferencesProvider.overrideWithValue(p)],
);

void main() {
  group('SharedPreferencesFavouriteRepository', () {
    test('adds, removes and never duplicates', () async {
      final repo = SharedPreferencesFavouriteRepository(await prefs());
      await repo.add('mohinga');
      await repo.add('mohinga');
      await repo.add('prawn-curry');
      expect(await repo.getAll(), ['mohinga', 'prawn-curry']);
      await repo.remove('mohinga');
      await repo.remove('not-there');
      expect(await repo.getAll(), ['prawn-curry']);
    });

    test('collapses duplicates already present in storage', () async {
      final repo = SharedPreferencesFavouriteRepository(
        await prefs({
          SharedPreferencesFavouriteRepository.storageKey: ['a', 'b', 'a'],
        }),
      );
      expect(await repo.getAll(), ['a', 'b']);
    });

    test('survives a restart (new instance, same storage)', () async {
      final p = await prefs();
      await SharedPreferencesFavouriteRepository(p).add('tea-leaf-salad');
      final restarted = SharedPreferencesFavouriteRepository(
        await SharedPreferences.getInstance(),
      );
      expect(await restarted.getAll(), ['tea-leaf-salad']);
    });
  });

  group('favouritesProvider', () {
    test('loads stored favourites on start', () async {
      final c = container(
        await prefs({
          SharedPreferencesFavouriteRepository.storageKey: ['mohinga'],
        }),
      );
      addTearDown(c.dispose);
      c.read(favouritesProvider);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(favouritesProvider), ['mohinga']);
      expect(c.read(favouriteIdsProvider), {'mohinga'});
    });

    test('toggle adds, removes and persists', () async {
      final p = await prefs();
      final c = container(p);
      addTearDown(c.dispose);
      final notifier = c.read(favouritesProvider.notifier);
      await notifier.toggle('mohinga');
      await notifier.toggle('prawn-curry');
      expect(c.read(favouritesProvider), ['mohinga', 'prawn-curry']);
      await notifier.toggle('mohinga');
      expect(c.read(favouritesProvider), ['prawn-curry']);

      final restarted = container(p);
      addTearDown(restarted.dispose);
      restarted.read(favouritesProvider);
      await Future<void>.delayed(Duration.zero);
      expect(restarted.read(favouritesProvider), ['prawn-curry']);
    });
  });
}
