import '../entities/product.dart';

/// Contrat (interface) que doit respecter toute implémentation
/// de source de données produits (mock JSON, fake API, vraie API...).
/// La couche présentation ne dépend jamais de l'implémentation concrète,
/// uniquement de cette abstraction.
abstract class ProductRepository {
  Future<List<Product>> fetchProducts();
}
