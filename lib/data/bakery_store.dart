import 'dart:math';

import 'package:korochka/data/pickup_slots.dart';
import 'package:korochka/data/seed_accounts.dart';
import 'package:korochka/data/seed_news.dart';
import 'package:korochka/data/seed_orders.dart';
import 'package:korochka/data/seed_products.dart';
import 'package:korochka/data/seed_reviews.dart';
import 'package:korochka/data/seed_stories.dart';
import 'package:korochka/data/store_results.dart';
import 'package:korochka/data/validation.dart';
import 'package:korochka/models/account.dart';
import 'package:korochka/models/cart_item.dart';
import 'package:korochka/models/news.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/models/review.dart';
import 'package:korochka/models/story.dart';
import 'package:material_ui/material_ui.dart';

export 'package:korochka/data/store_results.dart';

enum StaffOrdersFilter {
  active('Активные'),
  done('Завершённые'),
  all('Все');

  const StaffOrdersFilter(this.title);

  final String title;
}

class BakeryStore extends ChangeNotifier {
  BakeryStore({DateTime? now, this.isRegistrationOpen = true})
    : _fixedNow = now {
    _orders.addAll(seedOrders(this.now));
    _reviews.addAll(seedReviews(this.now));
  }

  final bool isRegistrationOpen;
  final DateTime? _fixedNow;
  final List<Account> _accounts = seedAccounts();
  final List<Product> _products = seedProducts();
  final List<CartItem> _cart = [];
  final List<Order> _orders = [];
  final List<Review> _reviews = [];
  final List<Story> _stories = seedStories();
  final List<News> news = seedNews();
  Account? _currentAccount;
  ThemeMode _themeMode = ThemeMode.light;

  DateTime get now => _fixedNow ?? DateTime.now();

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  Account? get currentAccount => _currentAccount;

  RegisterResult registerAccount({
    required String name,
    required String phone,
    required String password,
  }) {
    if (!isRegistrationOpen) {
      return RegisterResult.closed;
    }
    if (!isValidName(name)) {
      return RegisterResult.invalidName;
    }
    final normalizedPhone = normalizePhone(phone);
    if (normalizedPhone == null) {
      return RegisterResult.invalidPhone;
    }
    if (!isValidPassword(password)) {
      return RegisterResult.invalidPassword;
    }
    if (_findAccount(normalizedPhone) != null) {
      return RegisterResult.phoneTaken;
    }
    final account = Account(
      name: name.trim(),
      phone: normalizedPhone,
      password: password,
    );
    _accounts.add(account);
    _currentAccount = account;
    notifyListeners();
    return RegisterResult.success;
  }

  bool loginAccount({required String phone, required String password}) {
    final normalizedPhone = normalizePhone(phone);
    if (normalizedPhone == null) {
      return false;
    }
    final account = _findAccount(normalizedPhone);
    if (account == null || account.password != password) {
      return false;
    }
    _currentAccount = account;
    notifyListeners();
    return true;
  }

  void logoutAccount() {
    _currentAccount = null;
    _cart.clear();
    notifyListeners();
  }

  void setAvatar(Avatar avatar) {
    final account = _currentAccount;
    if (account == null) {
      return;
    }
    account.avatar = avatar;
    notifyListeners();
  }

  bool checkPassword(String password) {
    final account = _currentAccount;
    return account != null && account.password == password;
  }

  bool changePassword({required String current, required String next}) {
    final account = _currentAccount;
    if (account == null || !checkPassword(current)) {
      return false;
    }
    if (!isValidPassword(next)) {
      return false;
    }
    account.password = next;
    notifyListeners();
    return true;
  }

  Product? findProduct(int id) {
    return _products.where((product) => product.id == id).firstOrNull;
  }

  List<Product> listProducts(ProductCategory? category) {
    if (category == null) {
      return _products.toList();
    }
    return _products.where((product) => product.category == category).toList();
  }

  void setProductAvailability(int productId, bool isAvailable) {
    findProduct(productId)?.isAvailable = isAvailable;
    notifyListeners();
  }

  List<CartItem> get cart => _cart.toList();

  int get cartCount {
    var count = 0;
    for (final item in _cart) {
      count += item.quantity;
    }
    return count;
  }

  int get cartTotal {
    var total = 0;
    for (final item in _cart) {
      total += item.total;
    }
    return total;
  }

  bool get cartHasUnavailable {
    return _cart.any((item) => !item.product.isAvailable);
  }

  int getCartQuantity(int productId) {
    return _findCartItem(productId)?.quantity ?? 0;
  }

  CartAddResult addCartItem(Product product, {int quantity = 1}) {
    if (!product.isAvailable) {
      return CartAddResult.unavailable;
    }
    final item = _findCartItem(product.id);
    final current = item?.quantity ?? 0;
    final wanted = current + quantity;
    final next = min(wanted, maxQuantityPerItem);
    if (next == current) {
      return CartAddResult.limitReached;
    }
    if (item == null) {
      _cart.add(CartItem(product: product, quantity: next));
    } else {
      item.quantity = next;
    }
    notifyListeners();
    if (next < wanted) {
      return CartAddResult.limitReached;
    }
    return CartAddResult.added;
  }

  void changeCartQuantity(int productId, int delta) {
    final item = _findCartItem(productId);
    if (item == null) {
      return;
    }
    item.quantity = min(item.quantity + delta, maxQuantityPerItem);
    if (item.quantity < 1) {
      _cart.remove(item);
    }
    notifyListeners();
  }

  void removeCartItem(int productId) {
    _cart.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  List<Order> get orders => _orders.reversed.toList();

  List<Order> get myOrders {
    final account = _currentAccount;
    if (account == null) {
      return [];
    }
    return orders
        .where((order) => order.customerPhone == account.phone)
        .toList();
  }

  Order? get activeOrder {
    for (final order in myOrders) {
      if (!order.status.isFinal) {
        return order;
      }
    }
    return null;
  }

  List<Order> listStaffOrders(StaffOrdersFilter filter) {
    final orders = <Order>[];
    for (final order in _orders) {
      if (filter == StaffOrdersFilter.active && order.status.isFinal) {
        continue;
      }
      if (filter == StaffOrdersFilter.done && !order.status.isFinal) {
        continue;
      }
      orders.add(order);
    }
    orders.sort((first, second) {
      if (first.pickupTime != second.pickupTime) {
        return first.pickupTime.compareTo(second.pickupTime);
      }
      return first.number.compareTo(second.number);
    });
    return orders;
  }

  Order? findOrder(int number) {
    return _orders.where((order) => order.number == number).firstOrNull;
  }

  PlaceOrderResult placeOrder({
    required DateTime pickupTime,
    required PaymentMethod paymentMethod,
    String comment = '',
  }) {
    final account = _currentAccount;
    if (account == null) {
      return const OrderRejected(OrderRejection.notSignedIn);
    }
    if (_cart.isEmpty) {
      return const OrderRejected(OrderRejection.emptyCart);
    }
    if (cartHasUnavailable) {
      return const OrderRejected(OrderRejection.unavailableItems);
    }
    if (!listPickupSlots(now).contains(pickupTime)) {
      return const OrderRejected(OrderRejection.slotExpired);
    }
    final items = <OrderItem>[];
    for (final cartItem in _cart) {
      items.add(
        OrderItem(
          productId: cartItem.product.id,
          productName: cartItem.product.name,
          price: cartItem.product.price,
          quantity: cartItem.quantity,
        ),
      );
    }
    final order = Order(
      number: _nextOrderNumber(),
      items: items,
      customerName: account.name,
      customerPhone: account.phone,
      pickupTime: pickupTime,
      paymentMethod: paymentMethod,
      createdAt: now,
      comment: comment.trim(),
    );
    _orders.add(order);
    _cart.clear();
    notifyListeners();
    return OrderPlaced(order);
  }

  bool advanceOrderStatus(int number) {
    final order = findOrder(number);
    if (order == null) {
      return false;
    }
    final nextStatus = order.status.next;
    if (nextStatus == null) {
      return false;
    }
    order.status = nextStatus;
    notifyListeners();
    return true;
  }

  int repeatOrder(int number) {
    final order = findOrder(number);
    if (order == null || !_isOwnOrder(order)) {
      return 0;
    }
    var addedCount = 0;
    for (final item in order.items) {
      final product = findProduct(item.productId);
      if (product == null) {
        continue;
      }
      final result = addCartItem(product, quantity: item.quantity);
      if (result != CartAddResult.unavailable) {
        addedCount++;
      }
    }
    return addedCount;
  }

  bool cancelOrder(int number) {
    final order = findOrder(number);
    if (order == null) {
      return false;
    }
    final byStaff = _isStaffSignedIn;
    if (!byStaff && !_isOwnOrder(order)) {
      return false;
    }
    if (!order.status.canBeCancelled(byStaff: byStaff)) {
      return false;
    }
    order.status = OrderStatus.cancelled;
    notifyListeners();
    return true;
  }

  List<Review> listReviews(int productId) {
    final reviews = _reviews
        .where((review) => review.productId == productId)
        .toList();
    reviews.sort((first, second) {
      return second.createdAt.compareTo(first.createdAt);
    });
    return reviews;
  }

  double? getProductRating(int productId) {
    final reviews = listReviews(productId);
    if (reviews.isEmpty) {
      return null;
    }
    var sum = 0;
    for (final review in reviews) {
      sum += review.rating;
    }
    return sum / reviews.length;
  }

  bool hasOwnReview(int productId) {
    final account = _currentAccount;
    if (account == null) {
      return false;
    }
    final reviews = listReviews(productId);
    return reviews.any((review) => review.authorPhone == account.phone);
  }

  bool canAddReview(int productId) {
    final account = _currentAccount;
    if (account == null || account.isStaff || hasOwnReview(productId)) {
      return false;
    }
    for (final order in myOrders) {
      if (order.status != OrderStatus.completed) {
        continue;
      }
      if (order.items.any((item) => item.productId == productId)) {
        return true;
      }
    }
    return false;
  }

  bool addReview({
    required int productId,
    required int rating,
    required String text,
  }) {
    final account = _currentAccount;
    if (account == null || !canAddReview(productId)) {
      return false;
    }
    if (rating < 1 || rating > 5 || !isValidReviewText(text)) {
      return false;
    }
    _reviews.add(
      Review(
        productId: productId,
        authorName: account.name,
        authorPhone: account.phone,
        rating: rating,
        text: text.trim(),
        createdAt: now,
      ),
    );
    notifyListeners();
    return true;
  }

  List<Story> listStories(int productId) {
    return _stories.where((story) => story.productId == productId).toList();
  }

  bool get _isStaffSignedIn => _currentAccount?.isStaff ?? false;

  bool _isOwnOrder(Order order) {
    final account = _currentAccount;
    return account != null &&
        !account.isStaff &&
        order.customerPhone == account.phone;
  }

  int _nextOrderNumber() {
    var last = 0;
    for (final order in _orders) {
      last = max(last, order.number);
    }
    return last + 1;
  }

  Account? _findAccount(String phone) {
    return _accounts.where((account) => account.phone == phone).firstOrNull;
  }

  CartItem? _findCartItem(int productId) {
    return _cart.where((item) => item.product.id == productId).firstOrNull;
  }
}
