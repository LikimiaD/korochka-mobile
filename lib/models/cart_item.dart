import 'package:korochka/models/product.dart';

const int maxQuantityPerItem = 20;

class CartItem {
  CartItem({required this.product, this.quantity = 1});

  final Product product;
  int quantity;

  int get total => product.price * quantity;
}
