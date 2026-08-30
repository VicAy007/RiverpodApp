import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_datasource.dart';

/// Implémentation concrète de [FavoritesRepository], basée sur
/// [FavoritesLocalDataSource]. Isole totalement la logique métier des
/// favoris (dans le notifier Riverpod) du mécanisme de stockage physique.
class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource dataSource;

  FavoritesRepositoryImpl({required this.dataSource});

  @override
  Future<Set<String>> loadFavoriteIds() async => dataSource.getFavoriteIds();

  @override
  Future<void> saveFavoriteIds(Set<String> ids) => dataSource.setFavoriteIds(ids);
}
