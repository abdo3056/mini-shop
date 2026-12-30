import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/data_sources/mock_product_data_source.dart';
import '../../data/models/product.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../../data/repositories/mock_product_repository.dart';
import '../cart/cart_view.dart';
import '../cart/cart_view_model.dart';
import '../login/login_view.dart';
import '../product_details/product_details_view.dart';
import '../profile/profile_view.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';
import 'products_view_model.dart';

class ProductsView extends StatefulWidget {
  const ProductsView({super.key});

  @override
  State<ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<ProductsView> {
  final ProductsViewModel _viewModel = ProductsViewModel(
    MockProductRepository(MockProductDataSource()),
  );
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel.loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _openDetails(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ProductDetailsView(product: product),
      ),
    );
  }

  Future<void> _handleProfileNavigation() async {
    final MockAuthRepository authRepo = MockAuthRepository();
    final String? token = await authRepo.getToken();

    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const ProfileView(),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const LoginView(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Account',
            icon: const Icon(Icons.person_outline),
            onPressed: _handleProfileNavigation,
          ),
          Consumer<CartViewModel>(
            builder: (BuildContext context, CartViewModel cart, Widget? child) {
              return IconButton(
                tooltip: 'Cart',
                icon: _CartIcon(count: cart.itemCount),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => const CartView(),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (BuildContext context, Widget? child) {
          return Column(
            children: <Widget>[
              // Search Bar & Sorting Options
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: _viewModel.setSearchQuery,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search products...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    _viewModel.setSearchQuery('');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    PopupMenuButton<ProductSortOption>(
                      icon: Icon(
                        Icons.sort_rounded,
                        color:
                            _viewModel.selectedSortOption !=
                                ProductSortOption.none
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                      tooltip: 'Sort by',
                      onSelected: _viewModel.setSortOption,
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<ProductSortOption>>[
                            const PopupMenuItem<ProductSortOption>(
                              value: ProductSortOption.none,
                              child: Text('Default'),
                            ),
                            const PopupMenuItem<ProductSortOption>(
                              value: ProductSortOption.priceLowToHigh,
                              child: Text('Price: Low to High'),
                            ),
                            const PopupMenuItem<ProductSortOption>(
                              value: ProductSortOption.priceHighToLow,
                              child: Text('Price: High to Low'),
                            ),
                            const PopupMenuItem<ProductSortOption>(
                              value: ProductSortOption.nameAscending,
                              child: Text('Name: A-Z'),
                            ),
                          ],
                    ),
                  ],
                ),
              ),

              // Category Filter Chips Bar
              if (_viewModel.categories.length > 1)
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: _viewModel.categories.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final String category = _viewModel.categories[index];
                      final bool isSelected =
                          category == _viewModel.selectedCategory;
                      return ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (bool selected) {
                          if (selected) {
                            _viewModel.selectCategory(category);
                          }
                        },
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                        backgroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: AppSpacing.xs),

              // Product Grid & State Views
              Expanded(
                child: Builder(
                  builder: (BuildContext context) {
                    if (_viewModel.isLoading) {
                      return const LoadingView(message: 'Loading...');
                    }

                    if (_viewModel.errorMessage != null) {
                      return ErrorView(
                        message: _viewModel.errorMessage!,
                        onRetry: _viewModel.loadProducts,
                      );
                    }

                    if (_viewModel.isEmpty) {
                      // Empty because of a filter is a different message from
                      // empty because the shop has nothing.
                      if (_viewModel.hasActiveFilters) {
                        return EmptyView(
                          message: 'No products match your search.',
                          actionLabel: 'Clear filters',
                          onAction: () {
                            _searchController.clear();
                            _viewModel.clearFilters();
                          },
                        );
                      }
                      return EmptyView(
                        message: 'No products are available right now.',
                        actionLabel: 'Refresh',
                        onAction: _viewModel.loadProducts,
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: _viewModel.loadProducts,
                      child: GridView.builder(
                        padding: const EdgeInsets.all(AppSpacing.screenPadding),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.68,
                            ),
                        itemCount: _viewModel.products.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Product product = _viewModel.products[index];
                          return ProductCard(
                            product: product,
                            onTap: () => _openDetails(product),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartIcon extends StatelessWidget {
  const _CartIcon({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) {
      return const Icon(Icons.shopping_cart_outlined);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        const Icon(Icons.shopping_cart_outlined),
        Positioned(
          top: -4,
          right: -6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            constraints: const BoxConstraints(minWidth: 16),
            height: 16,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              count > 99 ? '99+' : '$count',
              style: const TextStyle(
                fontSize: 10,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}