import 'package:flutter/foundation.dart';

/// Entité métier représentant un produit (sneaker).
/// Ne contient aucune logique d'UI ni de persistance : c'est un modèle pur,
/// immuable (tous les champs sont `final`) et comparable par valeur
/// (==/hashCode) afin que Riverpod puisse détecter correctement les
/// changements réels d'état et éviter les rebuilds inutiles.
@immutable
class Product {
  final String id;
  final String name;
  final String brand;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final double rating;
  final bool inStock;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.rating,
    required this.inStock,
  })  : assert(price >= 0, 'Le prix ne peut pas être négatif'),
        assert(rating >= 0 && rating <= 5, 'La note doit être comprise entre 0 et 5');

  @override
  bool operator ==(Object other) => identical(this, other) || (other is Product && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Product(id: $id, name: $name)';
}
