/// Stores favourite recipe IDs. Implementations must keep IDs unique and in
/// the order they were added.
abstract class FavouriteRepository {
  Future<List<String>> getAll();
  Future<void> add(String recipeId);
  Future<void> remove(String recipeId);
}
