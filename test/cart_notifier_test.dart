import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kickshub/domain/entities/product.dart';
import 'package:kickshub/presentation/providers/cart_providers.dart';

const _product = Product(
  id: 'p1',
  name: 'Air Pulse 90',
  brand: 'Novarun',
  description: 'desc',
  price: 100,
  imageUrl: 'https://example.com/img.png',
  category: 'Running',
  rating: 4.5,
  inStock: true,
);

const _product2 = Product(
  id: 'p2',
  name: 'Urban Glide',
  brand: 'CityStep',
  description: 'desc2',
  price: 50,
  imageUrl: 'https://example.com/img2.png',
  category: 'Lifestyle',
  rating: 4.0,
  inStock: true,
);

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  test('adding a product for the first time sets quantity to 1', () {
    container.read(cartProvider.notifier).addProduct(_product);

    final cart = container.read(cartProvider);
    expect(cart.length, 1);
    expect(cart.first.quantity, 1);
  });

  test('adding the same product twice increments quantity instead of duplicating', () {
    final notifier = container.read(cartProvider.notifier);
    notifier.addProduct(_product);
    notifier.addProduct(_product);

    final cart = container.read(cartProvider);
    expect(cart.length, 1);
    expect(cart.first.quantity, 2);
  });

  test('incrementQuantity increases the quantity of the matching item only', () {
    final notifier = container.read(cartProvider.notifier);
    notifier.addProduct(_product);
    notifier.addProduct(_product2);
    notifier.incrementQuantity(_product.id);

    final cart = container.read(cartProvider);
    expect(cart.firstWhere((i) => i.product.id == _product.id).quantity, 2);
    expect(cart.firstWhere((i) => i.product.id == _product2.id).quantity, 1);
  });

  test('decrementQuantity removes the item once it reaches zero', () {
    final notifier = container.read(cartProvider.notifier);
    notifier.addProduct(_product); // quantity 1
    notifier.decrementQuantity(_product.id); // should remove it

    expect(container.read(cartProvider), isEmpty);
  });

  test('removeProduct removes only the targeted item', () {
    final notifier = container.read(cartProvider.notifier);
    notifier.addProduct(_product);
    notifier.addProduct(_product2);
    notifier.removeProduct(_product.id);

    final cart = container.read(cartProvider);
    expect(cart.length, 1);
    expect(cart.first.product.id, _product2.id);
  });

  test('cartTotalProvider correctly sums subtotal across items', () {
    final notifier = container.read(cartProvider.notifier);
    notifier.addProduct(_product); // 100
    notifier.addProduct(_product); // qty 2 -> 200
    notifier.addProduct(_product2); // 50

    expect(container.read(cartTotalProvider), 250);
  });

  test('cartItemCountProvider sums quantities, not distinct products', () {
    final notifier = container.read(cartProvider.notifier);
    notifier.addProduct(_product);
    notifier.addProduct(_product);
    notifier.addProduct(_product2);

    expect(container.read(cartItemCountProvider), 3);
  });

  test('clear empties the cart', () {
    final notifier = container.read(cartProvider.notifier);
    notifier.addProduct(_product);
    notifier.addProduct(_product2);
    notifier.clear();

    expect(container.read(cartProvider), isEmpty);
  });
}
