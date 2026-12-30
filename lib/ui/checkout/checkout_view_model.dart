import 'package:flutter/foundation.dart';

import '../cart/cart_view_model.dart';

/// State and logic for the Checkout screen.
///
/// The money is not stored here: it is read from the shared [CartViewModel],
/// which already asked the Domain layer for it. That way the cart and the
/// checkout can never show two different totals.
class CheckoutViewModel extends ChangeNotifier {
  CheckoutViewModel(this._cart) {
    // Rebuild the checkout when the cart changes under it.
    _cart.addListener(_onCartChanged);
  }

  final CartViewModel _cart;

  bool _isPlacing = false;
  bool _isPlaced = false;

  String? _errorMessage;
  String? _nameError;
  String? _phoneError;
  String? _addressError;

  // Kept after the cart is cleared, so the success panel can still show them.
  double _orderTotal = 0;
  String _customerName = '';

  double get subtotal => _cart.subtotal;

  double get discount => _cart.discount;

  double get total => _cart.total;

  /// The coupon the cart is using, so the summary can name it.
  String? get appliedCoupon => _cart.appliedCoupon;

  bool get isPlacing => _isPlacing;

  bool get isPlaced => _isPlaced;

  bool get isCartEmpty => _cart.isEmpty;

  String? get errorMessage => _errorMessage;

  String? get nameError => _nameError;

  String? get phoneError => _phoneError;

  String? get addressError => _addressError;

  /// The total of the order that was just placed.
  double get orderTotal => _orderTotal;

  String get customerName => _customerName;

  /// Clears the red messages as soon as the user starts typing again.
  void clearErrors() {
    if (_errorMessage == null &&
        _nameError == null &&
        _phoneError == null &&
        _addressError == null) {
      return;
    }
    _errorMessage = null;
    _nameError = null;
    _phoneError = null;
    _addressError = null;
    notifyListeners();
  }

  /// Validates the address, simulates the network, empties the cart and
  /// switches the screen to its success state.
  ///
  /// Returns `true` when the order went through, so the View can react
  /// (for example by closing the keyboard).
  Future<bool> placeOrder({
    required String name,
    required String phone,
    required String address,
  }) async {
    _errorMessage = null;

    if (!_validate(name: name, phone: phone, address: address)) {
      notifyListeners();
      return false;
    }

    if (_cart.isEmpty) {
      _errorMessage = 'Your cart is empty.';
      notifyListeners();
      return false;
    }

    _isPlacing = true;
    notifyListeners();

    // Pretend the order is being sent to a server.
    await Future<void>.delayed(const Duration(milliseconds: 800));

    _customerName = name.trim();
    _orderTotal = _cart.total;

    // Success first, then empty the cart, so the screen never shows the
    // "your cart is empty" state for a frame in the middle of the hand-off.
    _isPlaced = true;
    _isPlacing = false;
    _cart.clear();

    notifyListeners();
    return true;
  }

  bool _validate({
    required String name,
    required String phone,
    required String address,
  }) {
    _nameError = null;
    _phoneError = null;
    _addressError = null;

    final String cleanName = name.trim();
    if (cleanName.length < 3) {
      _nameError = 'Enter your full name.';
    }

    // Spaces and dashes are allowed in what the user types, digits are not
    // optional: 01012345678 or +20 101 234 5678.
    final String cleanPhone = phone.replaceAll(RegExp(r'[\s-]'), '');
    final bool phoneLooksReal = RegExp(r'^\+?[0-9]{10,15}$')
        .hasMatch(cleanPhone);
    if (cleanPhone.isEmpty) {
      _phoneError = 'Enter your phone number.';
    } else if (!phoneLooksReal) {
      _phoneError = 'Enter a valid phone number (10 to 15 digits).';
    }

    if (address.trim().length < 5) {
      _addressError = 'Enter your delivery address.';
    }

    return _nameError == null && _phoneError == null && _addressError == null;
  }

  void _onCartChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _cart.removeListener(_onCartChanged);
    super.dispose();
  }
}
