import 'package:flutter/foundation.dart';

import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';
import '../../domain/cart_calculator.dart';

class CartViewModel extends ChangeNotifier {
  final List<CartItem> _items = <CartItem>[];
  String? _couponCode;
  String? _couponMessage;
  CartTotals _totals = CartTotals.empty;

  List<CartItem> get items => List<CartItem>.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  int get itemCount {
    int count = 0;
    for (final CartItem item in _items) {
      count += item.quantity;
    }
    return count;
  }

  double get subtotal => _totals.subtotal;

  double get discount => _totals.discount;

  double get total => _totals.total;

  String? get appliedCoupon => _totals.appliedCoupon;

  bool get hasCoupon => _totals.hasCoupon;

  String? get couponMessage => _couponMessage ?? _totals.couponMessage;

  void add(Product product, {int quantity = 1}) {
    final int amount = quantity < 1 ? 1 : quantity;
    final int index = _indexOf(product.id);

    if (index == -1) {
      _items.add(CartItem(product: product, quantity: amount));
    } else {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + amount,
      );
    }

    _recalculate();
    notifyListeners();
  }

  void remove(String productId) {
    final int index = _indexOf(productId);
    if (index == -1) {
      return;
    }
    _items.removeAt(index);
    _recalculate();
    notifyListeners();
  }

  void increase(String productId) {
    final int index = _indexOf(productId);
    if (index == -1) {
      return;
    }
    _items[index] = _items[index].copyWith(
      quantity: _items[index].quantity + 1,
    );
    _recalculate();
    notifyListeners();
  }

  void decrease(String productId) {
    final int index = _indexOf(productId);
    if (index == -1 || _items[index].quantity <= 1) {
      return;
    }
    _items[index] = _items[index].copyWith(
      quantity: _items[index].quantity - 1,
    );
    _recalculate();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _couponCode = null;
    _couponMessage = null;
    _recalculate();
    notifyListeners();
  }

  void applyCoupon(String rawCode) {
    final String code = rawCode.trim().toUpperCase();
    _couponCode = code.isEmpty ? null : code;
    _recalculate();
    _couponMessage = code.isEmpty ? 'Enter a coupon code.' : null;
    notifyListeners();
  }

  void removeCoupon() {
    _couponCode = null;
    _couponMessage = null;
    _recalculate();
    notifyListeners();
  }

  int _indexOf(String productId) {
    for (int i = 0; i < _items.length; i++) {
      if (_items[i].product.id == productId) {
        return i;
      }
    }
    return -1;
  }

  List<CartLine> _lines() {
    return _items
        .map(
          (CartItem item) => CartLine(
            productId: item.product.id,
            unitPrice: item.product.price,
            quantity: item.quantity,
          ),
        )
        .toList();
  }

  void _recalculate() {
    _totals = CartCalculator.calculate(_lines(), couponCode: _couponCode);
    // Any cart change clears the "you pressed Apply with an empty field"
    // message; a coupon rejection comes back from the calculator above.
    _couponMessage = null;
  }
}
