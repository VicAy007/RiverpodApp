import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/favorites_local_datasource.dart';
import '../../data/datasources/product_local_datasource.dart';
import '../../data/repositories/favorites_repository_impl.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../../domain/repositories/product_repository.dart';

/// PROVIDER 1 — sharedPreferencesProvider
/// Type   : FutureProvider<SharedPreferences>
/// Rôle   : expose une instance unique de SharedPreferences, nécessaire
///          à la persistance locale des favoris.
/// Usage  : injectée dans [favoritesLocalDataSourceProvider].
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) {
  return SharedPreferences.getInstance();
});

/// PROVIDER 2 — productLocalDataSourceProvider
/// Type   : Provider<ProductLocalDataSource>
/// Rôle   : fournit la source de données brute (fake API / JSON local).
/// Usage  : injectée dans [productRepositoryProvider].
final productLocalDataSourceProvider = Provider<ProductLocalDataSource>((ref) {
  return ProductLocalDataSource();
});

/// PROVIDER 3 — productRepositoryProvider
/// Type   : Provider<ProductRepository>
/// Rôle   : expose l'abstraction du repository à toute la couche présentation,
///          qui ne connaît donc jamais l'implémentation concrète ni la source
///          de données brute (inversion de dépendance).
/// Usage  : consommé par productsProvider.
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final dataSource = ref.watch(productLocalDataSourceProvider);
  return ProductRepositoryImpl(dataSource: dataSource);
});

/// favoritesLocalDataSourceProvider
/// Type   : FutureProvider<FavoritesLocalDataSource>
/// Rôle   : construit la source de données locale des favoris, une fois
///          SharedPreferences disponible.
/// Usage  : injectée dans [favoritesRepositoryProvider].
final favoritesLocalDataSourceProvider = FutureProvider<FavoritesLocalDataSource>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return FavoritesLocalDataSource(prefs);
});

/// favoritesRepositoryProvider
/// Type   : FutureProvider<FavoritesRepository>
/// Rôle   : expose l'abstraction du repository des favoris à la couche
///          présentation. Le notifier des favoris ne touche donc plus
///          jamais SharedPreferences directement (même pattern que pour
///          les produits : UI → Provider → Repository → DataSource).
/// Usage  : consommé par FavoritesNotifier.
final favoritesRepositoryProvider = FutureProvider<FavoritesRepository>((ref) async {
  final dataSource = await ref.watch(favoritesLocalDataSourceProvider.future);
  return FavoritesRepositoryImpl(dataSource: dataSource);
});
