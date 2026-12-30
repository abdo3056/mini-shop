import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/domain/cart_calculator.dart';

/// The Domain layer has no widgets and no network, so these tests are plain
/// Dart: build some lines, ask for the totals, compare numbers.
void main() {
  group('subtotal', () {
    test('an empty cart is zero and has no coupon error', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[]);

      expect(totals.subtotal, 0);
      expect(totals.discount, 0);
      expect(totals.total, 0);
      expect(totals.appliedCoupon, isNull);
      expect(totals.couponError, isNull);
    });

    test('a line costs unit price times quantity', () {
      const CartLine line = CartLine(
        productId: 'p1',
        unitPrice: 129,
        quantity: 2,
      );
      expect(line.lineTotal, 258);
    });

    test('the subtotal adds every line', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 129, quantity: 2),
        const CartLine(productId: 'p2', unitPrice: 449, quantity: 1),
      ]);

      expect(totals.subtotal, 707);
      expect(totals.total, 707);
    });
  });

  group('coupons', () {
    test('SAVE10 takes 10% off with no minimum', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 100, quantity: 1),
      ], couponCode: 'SAVE10');

      expect(totals.appliedCoupon, 'SAVE10');
      expect(totals.discount, 10);
      expect(totals.total, 90);
      expect(totals.couponError, isNull);
    });

    test('WELCOME25 takes 25% off but never more than 300', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 2000, quantity: 1),
      ], couponCode: 'WELCOME25');

      // 25% of 2000 is 500, which is capped at 300.
      expect(totals.discount, 300);
      expect(totals.total, 1700);
    });

    test('WELCOME25 uses the real percentage below the cap', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 800, quantity: 1),
      ], couponCode: 'WELCOME25');

      // 25% of 800 is 200, under the 300 cap.
      expect(totals.discount, 200);
      expect(totals.total, 600);
    });

    test('FLAT50 takes 50 off once the cart reaches 500', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 250, quantity: 2),
      ], couponCode: 'FLAT50');

      expect(totals.subtotal, 500);
      expect(totals.discount, 50);
      expect(totals.total, 450);
    });

    test('FLAT50 is rejected below its minimum', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 100, quantity: 2),
      ], couponCode: 'FLAT50');

      expect(totals.couponError, CouponError.belowMinimum);
      expect(totals.appliedCoupon, isNull);
      expect(totals.discount, 0);
      expect(totals.total, 200);
      expect(totals.couponMessage, contains('500'));
    });

    test('an unknown code is rejected and changes nothing', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 700, quantity: 1),
      ], couponCode: 'FREESTUFF');

      expect(totals.couponError, CouponError.unknownCode);
      expect(totals.discount, 0);
      expect(totals.total, 700);
      expect(totals.couponMessage, 'That coupon code is not valid.');
    });

    test('an expired code is rejected with its own reason', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 700, quantity: 1),
      ], couponCode: 'EXPIRED15');

      expect(totals.couponError, CouponError.expiredCode);
      expect(totals.discount, 0);
      expect(totals.couponMessage, 'This coupon code has expired.');
    });

    test('codes ignore case and spaces', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 200, quantity: 1),
      ], couponCode: '  save10  ');

      expect(totals.appliedCoupon, 'SAVE10');
      expect(totals.discount, 20);
    });

    test('no coupon means no discount', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 200, quantity: 1),
      ]);

      expect(totals.discount, 0);
      expect(totals.couponError, isNull);
      expect(totals.total, 200);
    });
  });

  group('money', () {
    test('the discount is rounded to 2 decimals', () {
      final CartTotals totals = CartCalculator.calculate(<CartLine>[
        const CartLine(productId: 'p1', unitPrice: 19.99, quantity: 3),
      ], couponCode: 'SAVE10');

      // 3 x 19.99 = 59.97, and 10% of that is 5.997 -> 6.00.
      expect(totals.subtotal, 59.97);
      expect(totals.discount, 6);
      expect(totals.total, 53.97);
    });

    test('the total is always the subtotal minus the discount', () {
      const List<CartLine> lines = <CartLine>[
        CartLine(productId: 'p1', unitPrice: 1299, quantity: 1),
        CartLine(productId: 'p2', unitPrice: 899, quantity: 2),
      ];

      for (final String? code in <String?>[
        null,
        'SAVE10',
        'WELCOME25',
        'FLAT50',
      ]) {
        final CartTotals totals = CartCalculator.calculate(
          lines,
          couponCode: code,
        );
        expect(
          totals.total,
          CartCalculator.roundMoney(totals.subtotal - totals.discount),
          reason: 'coupon $code',
        );
      }
    });
  });
}
