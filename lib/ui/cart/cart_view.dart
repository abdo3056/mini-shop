import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/price_format.dart';
import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';
import '../checkout/checkout_view.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/state_views.dart';
import 'cart_view_model.dart';

class CartView extends StatefulWidget {
  const CartView({super.key});
  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  final TextEditingController _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _openCheckout(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const CheckoutView(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Consumer<CartViewModel>(
        builder: (BuildContext context, CartViewModel cart, Widget? child) {
          if (cart.isEmpty) {
            return EmptyView(
              message: 'Your cart is empty.',
              icon: Icons.shopping_cart_outlined,
              actionLabel: 'Go back',
              onAction: () => Navigator.of(context).maybePop(),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: <Widget>[
              for (final CartItem item in cart.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _CartRow(item: item, cart: cart),
                ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Coupon code',
                hint: 'e.g. SAVE10',
                controller: _couponController,
                prefixIcon: Icons.local_offer_outlined,
                textInputAction: TextInputAction.done,
                onSubmitted: cart.applyCoupon,
              ),
              const SizedBox(height: AppSpacing.xs),
              _CouponStatus(cart: cart),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  if (cart.hasCoupon)
                    TextButton(
                      onPressed: () {
                        _couponController.clear();
                        cart.removeCoupon();
                      },
                      child: const Text('Remove'),
                    ),
                  TextButton(
                    onPressed: () => cart.applyCoupon(_couponController.text),
                    child: const Text('Apply'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              const Divider(),
              const SizedBox(height: AppSpacing.md),
              _SummaryRow(label: 'Subtotal', value: cart.subtotal),
              if (cart.discount > 0) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                _SummaryRow(
                  label: 'Discount',
                  value: cart.discount,
                  valueColor: AppColors.success,
                  prefix: '-',
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              const Divider(),
              const SizedBox(height: AppSpacing.md),
              _SummaryRow(label: 'Total', value: cart.total, isTotal: true),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<CartViewModel>(
        builder: (BuildContext context, CartViewModel cart, Widget? child) {
          if (cart.isEmpty) {
            return const SizedBox.shrink();
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: AppButton(
                label: 'Checkout',
                onPressed: () => _openCheckout(context),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CouponStatus extends StatelessWidget {
  const _CouponStatus({required this.cart});

  final CartViewModel cart;

  @override
  Widget build(BuildContext context) {
    final String? message = cart.couponMessage;

    if (message != null) {
      return Text(
        message,
        style: const TextStyle(
          fontSize: 12,
          height: 1.35,
          color: AppColors.danger,
        ),
      );
    }

    if (cart.hasCoupon) {
      return Text(
        '${cart.appliedCoupon} applied',
        style: const TextStyle(
          fontSize: 12,
          height: 1.35,
          fontWeight: FontWeight.w600,
          color: AppColors.success,
        ),
      );
    }

    return Text(
      'Try SAVE10, WELCOME26 or FLAT50.',
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.item, required this.cart});

  final CartItem item;
  final CartViewModel cart;

  @override
  Widget build(BuildContext context) {
    final Product product = item.product;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              product.imageUrl,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stackTrace) {
                    return Container(
                      width: 64,
                      height: 64,
                      color: AppColors.background,
                    );
                  },
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 32,
                        height: 32,
                      ),
                      onPressed: () => cart.remove(product.id),
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
                Text(
                  formatPrice(product.price),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    _StepButton(
                      icon: Icons.remove,
                      // At 1 the minus is disabled: removing the line is what
                      // the trash button above is for.
                      onPressed: item.quantity > 1
                          ? () => cart.decrease(product.id)
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '${item.quantity}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    _StepButton(
                      icon: Icons.add,
                      onPressed: () => cart.increase(product.id),
                    ),
                    // Expanded instead of Spacer: the price is pushed to the
                    // right and can shrink instead of overflowing the row.
                    Expanded(
                      child: Text(
                        formatPrice(item.lineTotal),
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(
            color: enabled ? AppColors.border : AppColors.border.withAlpha(120),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppColors.textPrimary : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.valueColor,
    this.prefix = '',
  });

  final String label;
  final double value;
  final bool isTotal;
  final Color? valueColor;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = isTotal
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.bodyMedium;

    return Row(
      children: <Widget>[
        Text(label, style: style),
        const Spacer(),
        Text(
          '$prefix${formatPrice(value)}',
          style: isTotal
              ? style?.copyWith(color: AppColors.primary)
              : style?.copyWith(color: valueColor),
        ),
      ],
    );
  }
}
