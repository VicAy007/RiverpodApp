import '../../core/errors/app_exceptions.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_datasource.dart';

/// Implémentation concrète du contrat [ProductRepository].
/// C'est le SEUL point de passage entre la couche data et la couche domaine.
/// Toute exception non identifiée est convertie en [UnknownAppException]
/// pour garantir que la couche domaine/présentation ne manipule jamais
/// une exception technique brute d'un package tiers.
class ProductRepositoryImpl implements ProductRepository {
  final ProductLocalDataSource dataSource;

  ProductRepositoryImpl({required this.dataSource});

  @override
  Future<List<Product>> fetchProducts() async {
    try {
      return await dataSource.getProducts();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnknownAppException();
    }
  }
}
