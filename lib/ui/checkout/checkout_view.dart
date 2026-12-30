import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/price_format.dart';
import '../cart/cart_view_model.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/error_banner.dart';
import '../widgets/state_views.dart';
import 'checkout_view_model.dart';

/// Delivery details plus the order summary, then a success panel.
///
/// The form state lives in [CheckoutViewModel]. The money is read from the
/// shared [CartViewModel], so the totals are exactly the ones the cart showed.
class CheckoutView extends StatefulWidget {
  const CheckoutView({super.key});

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder(CheckoutViewModel viewModel) async {
    // Close the keyboard first so the success panel is not hidden behind it.
    FocusScope.of(context).unfocus();

    await viewModel.placeOrder(
      name: _nameController.text,
      phone: _phoneController.text,
      address: _addressController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CheckoutViewModel>(
      // The cart is read from the provider above the routes, so this screen
      // and the Cart screen share one instance.
      create: (BuildContext context) =>
          CheckoutViewModel(context.read<CartViewModel>()),
      child: Consumer<CheckoutViewModel>(
        builder:
            (BuildContext context, CheckoutViewModel viewModel, Widget? child) {
              if (viewModel.isPlaced) {
                return _SuccessPanel(viewModel: viewModel);
              }

              return Scaffold(
                appBar: AppBar(title: const Text('Checkout')),
                body: viewModel.isCartEmpty
                    ? EmptyView(
                        message: 'Your cart is empty.',
                        icon: Icons.shopping_cart_outlined,
                        actionLabel: 'Back to products',
                        onAction: () => Navigator.of(context).maybePop(),
                      )
                    : _CheckoutForm(
                        viewModel: viewModel,
                        nameController: _nameController,
                        phoneController: _phoneController,
                        addressController: _addressController,
                      ),
                bottomNavigationBar: viewModel.isCartEmpty
                    ? null
                    : SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(
                            AppSpacing.screenPadding,
                          ),
                          child: AppButton(
                            label: 'Place order',
                            isLoading: viewModel.isPlacing,
                            onPressed: () => _placeOrder(viewModel),
                          ),
                        ),
                      ),
              );
            },
      ),
    );
  }
}

class _CheckoutForm extends StatelessWidget {
  const _CheckoutForm({
    required this.viewModel,
    required this.nameController,
    required this.phoneController,
    required this.addressController,
  });

  final CheckoutViewModel viewModel;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: <Widget>[
        if (viewModel.errorMessage != null) ...<Widget>[
          ErrorBanner(message: viewModel.errorMessage!),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(
          'Delivery address',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Full name',
          hint: 'Your full name',
          controller: nameController,
          prefixIcon: Icons.person_outline,
          textInputAction: TextInputAction.next,
          autofillHints: const <String>[AutofillHints.name],
          errorText: viewModel.nameError,
          onChanged: (_) => viewModel.clearErrors(),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Phone number',
          hint: '01xxxxxxxxx',
          controller: phoneController,
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.phone_outlined,
          textInputAction: TextInputAction.next,
          autofillHints: const <String>[AutofillHints.telephoneNumber],
          errorText: viewModel.phoneError,
          onChanged: (_) => viewModel.clearErrors(),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Address',
          hint: 'City, street, building number',
          controller: addressController,
          prefixIcon: Icons.location_on_outlined,
          textInputAction: TextInputAction.done,
          autofillHints: const <String>[AutofillHints.fullStreetAddress],
          errorText: viewModel.addressError,
          onChanged: (_) => viewModel.clearErrors(),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Payment', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              const Icon(Icons.payments_outlined, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Cash on delivery',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const Icon(Icons.check_circle, color: AppColors.success),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Order summary', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        _SummaryRow(label: 'Subtotal', value: viewModel.subtotal),
        if (viewModel.discount > 0) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          _SummaryRow(
            label: viewModel.appliedCoupon == null
                ? 'Discount'
                : 'Discount (${viewModel.appliedCoupon})',
            value: viewModel.discount,
            valueColor: AppColors.success,
            prefix: '-',
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        const Divider(),
        const SizedBox(height: AppSpacing.md),
        _SummaryRow(label: 'Total', value: viewModel.total, isTotal: true),
        if (viewModel.appliedCoupon == null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Coupons are applied in the cart.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

/// Shown after a successful order. No new route: the same screen swaps body.
class _SuccessPanel extends StatelessWidget {
  const _SuccessPanel({required this.viewModel});

  final CheckoutViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final String name = viewModel.customerName;
    final String greeting = name.isEmpty ? 'Thanks.' : 'Thanks, $name.';

    return Scaffold(
      // No back arrow: the way out is the button below, not a half-finished
      // checkout screen with an empty cart.
      appBar: AppBar(
        title: const Text('Checkout'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.success.withAlpha(28),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  size: 40,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Order placed',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$greeting Your order of ${formatPrice(viewModel.orderTotal)} '
                'is on its way.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'You pay cash when it arrives.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: 240,
                child: AppButton(
                  label: 'Back to products',
                  onPressed: () {
                    // Returns to the first screen (Products), dropping the
                    // cart and checkout routes that are no longer useful.
                    Navigator.of(context)
                        .popUntil((Route<dynamic> route) => route.isFirst);
                  },
                ),
              ),
            ],
          ),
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

  /// A sign to print before the amount, such as `-` on the discount row.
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
