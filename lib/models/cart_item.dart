import 'package:korochka/models/product.dart';

const int maxQuantityPerItem = 20;

class CartItem {
  CartItem({required this.product, this.quantity = 1});

  final Product product;
  final int quantity;

  int get total => product.price * quantity;

  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}
