import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/price_format.dart';
import '../../data/models/product.dart';
import '../cart/cart_view_model.dart';
import '../widgets/app_button.dart';

/// Shows one [Product] and lets the user pick a quantity.
///
/// The quantity is local screen state (`setState`) because nothing else in the
/// app needs it. "Add to cart" goes to the shared [CartViewModel].
class ProductDetailsView extends StatefulWidget {
  const ProductDetailsView({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<ProductDetailsView> {
  int _quantity = 1;

  void _addToCart(BuildContext context) {
    final CartViewModel cart = context.read<CartViewModel>();
    cart.add(widget.product, quantity: _quantity);

    final int count = cart.itemCount;
    final String itemsLabel = count == 1 ? '1 item' : '$count items';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added to cart. You now have $itemsLabel.'),
          duration: const Duration(seconds: 2),
          backgroundColor: AppColors.success,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;

    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: ListView(
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1.2,
            child: Image.network(
              product.imageUrl,
              fit: BoxFit.cover,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stackTrace) {
                    return Container(
                      color: AppColors.background,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        size: 40,
                        color: AppColors.textSecondary,
                      ),
                    );
                  },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  product.category.toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  product.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  formatPrice(product.price),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Description',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  // The mock data has no description field, so this is fixed
                  // text. With a real API it becomes `product.description`.
                  'A small everyday piece from the ${product.category} '
                  'collection. Durable materials, simple design, and made to '
                  'be used every day rather than saved for later.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    Text(
                      'Quantity',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    _QuantityStepper(
                      value: _quantity,
                      onDecrease: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                      onIncrease: () => setState(() => _quantity++),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Add to cart',
                  onPressed: () => _addToCart(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.value,
    this.onDecrease,
    this.onIncrease,
  });

  final int value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            onPressed: onDecrease,
            icon: const Icon(Icons.remove, size: 18),
          ),
          Text('$value', style: Theme.of(context).textTheme.titleMedium),
          IconButton(
            onPressed: onIncrease,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ),
    );
  }
}
