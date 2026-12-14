import 'package:korochka/models/cart_item.dart';
import 'package:korochka/models/order.dart';

enum RegisterResult {
  success,
  closed,
  invalidName,
  invalidPhone,
  invalidPassword,
  phoneTaken,
}

enum CartAddResult {
  added('Добавлено в корзину'),
  limitReached('В корзине уже максимум — $maxQuantityPerItem шт.'),
  unavailable('Товара сейчас нет в наличии');

  const CartAddResult(this.message);

  final String message;
}

enum OrderRejection {
  notSignedIn('Войдите, чтобы оформить заказ'),
  emptyCart('Корзина пуста'),
  unavailableItems('В корзине есть товары, которых нет в наличии'),
  slotExpired('Выбранное время уже недоступно, выберите другое');

  const OrderRejection(this.message);

  final String message;
}

sealed class PlaceOrderResult {
  const PlaceOrderResult();
}

final class OrderPlaced extends PlaceOrderResult {
  const OrderPlaced(this.order);

  final Order order;
}

final class OrderRejected extends PlaceOrderResult {
  const OrderRejected(this.reason);

  final OrderRejection reason;
}
