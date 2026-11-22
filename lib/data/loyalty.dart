import 'package:korochka/format/plural.dart';
import 'package:korochka/models/order.dart';

const int stampsPerGift = 6;

class LoyaltyCard {
  const LoyaltyCard({required this.stamps, required this.giftReady});

  final int stamps;
  final bool giftReady;
}

LoyaltyCard buildLoyaltyCard(List<Order> customerOrders) {
  final completedCount = customerOrders
      .where((order) => order.status == OrderStatus.completed)
      .length;
  if (completedCount == 0) {
    return const LoyaltyCard(stamps: 0, giftReady: false);
  }
  final stamps = completedCount % stampsPerGift;
  if (stamps == 0) {
    return const LoyaltyCard(stamps: stampsPerGift, giftReady: true);
  }
  return LoyaltyCard(stamps: stamps, giftReady: false);
}

String buildLoyaltyMessage(LoyaltyCard card) {
  if (card.giftReady) {
    return 'Карта заполнена! Круассан в подарок — покажите этот экран на кассе';
  }
  if (card.stamps == 0) {
    return 'Первый штамп — за первый полученный заказ';
  }
  final ordersLeft = stampsPerGift - card.stamps;
  final word = pluralizeOrders(ordersLeft);
  return 'Ещё $ordersLeft $word — и круассан в подарок';
}
