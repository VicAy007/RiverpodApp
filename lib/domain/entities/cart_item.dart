import 'package:flutter/foundation.dart';
import 'product.dart';

/// Représente une ligne du panier : un produit + une quantité.
/// Immuable et comparable par valeur, comme [Product].
@immutable
class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity})
      : assert(quantity > 0, 'La quantité doit être strictement positive');

  double get subtotal => product.price * quantity;

  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CartItem && other.product == product && other.quantity == quantity);

  @override
  int get hashCode => Object.hash(product, quantity);
}
