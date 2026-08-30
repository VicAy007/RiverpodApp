/// Contrat (interface) que doit respecter toute implémentation de
/// persistance des favoris. La couche présentation ne dépend jamais du
/// mécanisme concret (SharedPreferences aujourd'hui, autre solution demain).
abstract class FavoritesRepository {
  Future<Set<String>> loadFavoriteIds();
  Future<void> saveFavoriteIds(Set<String> ids);
}
