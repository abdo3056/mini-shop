library;

import '../core/utils/price_format.dart';

class CartLine {
  const CartLine({
    required this.productId,
    required this.unitPrice,
    required this.quantity,
  });
  final String productId;
  final double unitPrice;
  final int quantity;
  double get lineTotal => unitPrice * quantity;
}

enum CouponKind { percentage, flatAmount }

class Coupon {
  const Coupon({
    required this.code,
    required this.kind,
    required this.value,
    this.minSubtotal = 0,
    this.maxDiscount = 0,
    this.isExpired = false,
  });

  final String code;
  final CouponKind kind;
  final double value;
  final double minSubtotal;
  final double maxDiscount;
  final bool isExpired;
}

enum CouponError { unknownCode, expiredCode, belowMinimum }

class CartTotals {
  const CartTotals({
    required this.subtotal,
    required this.discount,
    required this.total,
    this.appliedCoupon,
    this.couponError,
    this.couponMessage,
  });

  static const CartTotals empty = CartTotals(
    subtotal: 0,
    discount: 0,
    total: 0,
  );

  final double subtotal;
  final double discount;
  final double total;
  final String? appliedCoupon;
  final CouponError? couponError;
  final String? couponMessage;

  bool get hasCoupon => appliedCoupon != null;
}

class CartCalculator {
  const CartCalculator._();
  static const List<Coupon> coupons = <Coupon>[
    // 10% off anything, no minimum.
    Coupon(code: 'SAVE10', kind: CouponKind.percentage, value: 10),
    // 25% off, but never more than 300 EGP.
    Coupon(
      code: 'WELCOME25',
      kind: CouponKind.percentage,
      value: 25,
      maxDiscount: 300,
    ),
    // 50 EGP off, only once the cart reaches 500 EGP.
    Coupon(
      code: 'FLAT50',
      kind: CouponKind.flatAmount,
      value: 50,
      minSubtotal: 500,
    ),
    // A real code that has already ended, so the app can say so.
    Coupon(
      code: 'EXPIRED15',
      kind: CouponKind.percentage,
      value: 15,
      isExpired: true,
    ),
  ];

  static CartTotals calculate(List<CartLine> lines, {String? couponCode}) {
    double rawSubtotal = 0;
    for (final CartLine line in lines) {
      rawSubtotal += line.lineTotal;
    }
    final double subtotal = roundMoney(rawSubtotal);

    if (subtotal <= 0) {
      return CartTotals.empty;
    }

    final String code = (couponCode ?? '').trim().toUpperCase();
    if (code.isEmpty) {
      return CartTotals(subtotal: subtotal, discount: 0, total: subtotal);
    }

    final Coupon? coupon = findCoupon(code);
    if (coupon == null) {
      return _rejected(
        subtotal,
        CouponError.unknownCode,
        'That coupon code is not valid.',
      );
    }

    if (coupon.isExpired) {
      return _rejected(
        subtotal,
        CouponError.expiredCode,
        'This coupon code has expired.',
      );
    }

    if (subtotal < coupon.minSubtotal) {
      return _rejected(
        subtotal,
        CouponError.belowMinimum,
        'This code needs a subtotal of at least '
        '${formatPrice(coupon.minSubtotal)}.',
      );
    }

    double rawDiscount = coupon.kind == CouponKind.percentage
        ? subtotal * coupon.value / 100
        : coupon.value;

    if (coupon.maxDiscount > 0 && rawDiscount > coupon.maxDiscount) {
      rawDiscount = coupon.maxDiscount;
    }

    if (rawDiscount > subtotal) {
      rawDiscount = subtotal;
    }

    final double discount = roundMoney(rawDiscount);
    return CartTotals(
      subtotal: subtotal,
      discount: discount,
      total: roundMoney(subtotal - discount),
      appliedCoupon: coupon.code,
    );
  }

  static Coupon? findCoupon(String code) {
    final String wanted = code.trim().toUpperCase();
    for (final Coupon coupon in coupons) {
      if (coupon.code == wanted) {
        return coupon;
      }
    }
    return null;
  }

  static double roundMoney(double value) => (value * 100).roundToDouble() / 100;

  static CartTotals _rejected(
    double subtotal,
    CouponError error,
    String message,
  ) {
    return CartTotals(
      subtotal: subtotal,
      discount: 0,
      total: subtotal,
      couponError: error,
      couponMessage: message,
    );
  }
}
