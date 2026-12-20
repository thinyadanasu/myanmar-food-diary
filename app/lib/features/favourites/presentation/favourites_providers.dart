import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/shared_preferences_favourite_repository.dart';
import '../domain/favourite_repository.dart';

/// Overridden in main() once SharedPreferences has loaded.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

final favouriteRepositoryProvider = Provider<FavouriteRepository>(
  (ref) => SharedPreferencesFavouriteRepository(
    ref.watch(sharedPreferencesProvider),
  ),
);

/// Favourite recipe IDs, in the order they were added.
class FavouritesNotifier extends Notifier<List<String>> {
  late final Future<void> _ready;

  FavouriteRepository get _repository => ref.read(favouriteRepositoryProvider);

  @override
  List<String> build() {
    _ready = _load();
    return const [];
  }

  Future<void> _load() async {
    state = await _repository.getAll();
  }

  Future<void> toggle(String recipeId) async {
    await _ready;
    if (state.contains(recipeId)) {
      state = [...state]..remove(recipeId);
      await _repository.remove(recipeId);
    } else {
      state = [...state, recipeId];
      await _repository.add(recipeId);
    }
  }
}

final favouritesProvider = NotifierProvider<FavouritesNotifier, List<String>>(
  FavouritesNotifier.new,
);

final favouriteIdsProvider = Provider<Set<String>>(
  (ref) => ref.watch(favouritesProvider).toSet(),
);
