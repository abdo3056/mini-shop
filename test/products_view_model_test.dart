import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop/core/result/result.dart';
import 'package:mini_shop/data/models/product.dart';
import 'package:mini_shop/data/repositories/product_repository.dart';
import 'package:mini_shop/ui/products/products_view_model.dart';

/// A hand-written fake that implements the repository *interface*.
///
/// No HTTP, no mock data source, no `SharedPreferences`: the ViewModel cannot
/// tell the difference, which is the whole point of depending on
/// [ProductRepository] instead of on a concrete class.
class FakeProductRepository implements ProductRepository {
  FakeProductRepository({
    this.products = const <Product>[],
    this.shouldFail = false,
  });

  final List<Product> products;

  /// Flipped by a test to make the next call fail (the retry test does this).
  bool shouldFail;

  int callCount = 0;

  @override
  Future<Result<List<Product>>> getProducts() async {
    callCount++;

    if (shouldFail) {
      return const Result<List<Product>>.failure(
        'Could not load the products. Please try again.',
      );
    }

    return Result<List<Product>>.success(products);
  }
}

const List<Product> _twoProducts = <Product>[
  Product(
    id: 'p1',
    name: 'Aurora Headphones',
    price: 1299,
    imageUrl: 'https://example.com/1.jpg',
    category: 'Electronics',
  ),
  Product(
    id: 'p2',
    name: 'Linen Notebook',
    price: 129,
    imageUrl: 'https://example.com/2.jpg',
    category: 'Stationery',
  ),
];

/// Four products across three categories, used by the filtering tests.
const List<Product> _shop = <Product>[
  Product(
    id: 'p1',
    name: 'Aurora Headphones',
    price: 1299,
    imageUrl: 'https://example.com/1.jpg',
    category: 'Electronics',
  ),
  Product(
    id: 'p2',
    name: 'White Sneakers',
    price: 899,
    imageUrl: 'https://example.com/2.jpg',
    category: 'Shoes',
  ),
  Product(
    id: 'p3',
    name: 'Notebook A5',
    price: 129,
    imageUrl: 'https://example.com/3.jpg',
    category: 'Stationery',
  ),
  Product(
    id: 'p4',
    name: 'Redmi Smart Watch',
    price: 1899,
    imageUrl: 'https://example.com/4.jpg',
    category: 'Electronics',
  ),
];

Future<ProductsViewModel> _loadedShop() async {
  final ProductsViewModel viewModel = ProductsViewModel(
    FakeProductRepository(products: _shop),
  );
  await viewModel.loadProducts();
  return viewModel;
}

void main() {
  test('starts idle: not loading, no error, no products', () {
    final ProductsViewModel viewModel = ProductsViewModel(
      FakeProductRepository(),
    );

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.products, isEmpty);
  });

  test('loading -> data', () async {
    final FakeProductRepository repository = FakeProductRepository(
      products: _twoProducts,
    );
    final ProductsViewModel viewModel = ProductsViewModel(repository);

    final List<String> states = <String>[];
    viewModel.addListener(() {
      if (viewModel.isLoading) {
        states.add('loading');
      } else if (viewModel.errorMessage != null) {
        states.add('error');
      } else {
        states.add('data:${viewModel.products.length}');
      }
    });

    final Future<void> loading = viewModel.loadProducts();

    // The loading state is set before the repository answers.
    expect(viewModel.isLoading, isTrue);

    await loading;

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.products.length, 2);
    expect(viewModel.products.first.name, 'Aurora Headphones');
    expect(viewModel.hasProducts, isTrue);
    expect(states, <String>['loading', 'data:2']);
  });

  test('loading -> error, and the products list is cleared', () async {
    final ProductsViewModel viewModel = ProductsViewModel(
      FakeProductRepository(products: _twoProducts, shouldFail: true),
    );

    await viewModel.loadProducts();

    expect(viewModel.isLoading, isFalse);
    expect(
      viewModel.errorMessage,
      'Could not load the products. Please try again.',
    );
    expect(viewModel.products, isEmpty);
    // Failed is not the same as empty.
    expect(viewModel.isEmpty, isFalse);
  });

  test('loading -> empty', () async {
    final ProductsViewModel viewModel = ProductsViewModel(
      FakeProductRepository(products: const <Product>[]),
    );

    await viewModel.loadProducts();

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.products, isEmpty);
    expect(viewModel.isEmpty, isTrue);
  });

  test('the ViewModel exposes an unmodifiable list', () async {
    final ProductsViewModel viewModel = ProductsViewModel(
      FakeProductRepository(products: _twoProducts),
    );

    await viewModel.loadProducts();

    expect(
      () => viewModel.products.add(_twoProducts.first),
      throwsUnsupportedError,
    );
  });

  test('a second load while one is running is ignored', () async {
    final FakeProductRepository repository = FakeProductRepository(
      products: _twoProducts,
    );
    final ProductsViewModel viewModel = ProductsViewModel(repository);

    final Future<void> first = viewModel.loadProducts();
    final Future<void> second = viewModel.loadProducts();

    await Future.wait<void>(<Future<void>>[first, second]);

    expect(repository.callCount, 1);
  });

  test('retry after an error recovers the list', () async {
    final FakeProductRepository repository = FakeProductRepository(
      products: _twoProducts,
      shouldFail: true,
    );
    final ProductsViewModel viewModel = ProductsViewModel(repository);

    await viewModel.loadProducts();
    expect(viewModel.errorMessage, isNotNull);

    repository.shouldFail = false;
    await viewModel.loadProducts();

    expect(viewModel.errorMessage, isNull);
    expect(viewModel.products.length, 2);
    expect(repository.callCount, 2);
  });

  test(
    'any ProductRepository implementation works (dependency inversion)',
    () async {
      // A completely different implementation, still accepted by the ViewModel.
      final ProductsViewModel viewModel = ProductsViewModel(
        _SingleProductRepository(),
      );

      await viewModel.loadProducts();

      expect(viewModel.products.length, 1);
      expect(viewModel.products.single.id, 'only-one');
    },
  );

  group('search, category and sort', () {
    test('the chips row starts with the All sentinel', () async {
      final ProductsViewModel viewModel = await _loadedShop();

      expect(ProductsViewModel.allCategories, 'All');
      expect(viewModel.categories.first, ProductsViewModel.allCategories);
      expect(viewModel.selectedCategory, ProductsViewModel.allCategories);
      expect(viewModel.hasActiveFilters, isFalse);
    });

    test('search matches the product name', () async {
      final ProductsViewModel viewModel = await _loadedShop();

      viewModel.setSearchQuery('sneak');

      expect(viewModel.products.length, 1);
      expect(viewModel.products.single.name, 'White Sneakers');
      expect(viewModel.hasActiveFilters, isTrue);
    });

    test('search matches the category too, ignoring case', () async {
      final ProductsViewModel viewModel = await _loadedShop();

      viewModel.setSearchQuery('  ELECTRO ');

      expect(viewModel.products.length, 2);
    });

    test('a category shows only that category', () async {
      final ProductsViewModel viewModel = await _loadedShop();

      viewModel.selectCategory('Shoes');

      expect(viewModel.products.length, 1);
      expect(viewModel.products.single.category, 'Shoes');
    });

    test('the All chip shows everything again', () async {
      final ProductsViewModel viewModel = await _loadedShop();

      viewModel.selectCategory('Shoes');
      viewModel.selectCategory(ProductsViewModel.allCategories);

      expect(viewModel.products.length, _shop.length);
    });

    test('clearFilters() leaves a full grid, not an empty one', () async {
      // Regression test. clearFilters() used to set a different label from
      // the one the filter check and the chips used, so after clearing, no
      // product matched and the grid went empty.
      final ProductsViewModel viewModel = await _loadedShop();

      viewModel.setSearchQuery('sneak');
      viewModel.selectCategory('Shoes');
      viewModel.setSortOption(ProductSortOption.priceHighToLow);
      expect(viewModel.products.length, 1);

      viewModel.clearFilters();

      expect(viewModel.searchQuery, isEmpty);
      expect(viewModel.selectedCategory, ProductsViewModel.allCategories);
      expect(viewModel.selectedSortOption, ProductSortOption.none);
      expect(viewModel.hasActiveFilters, isFalse);
      expect(viewModel.products.length, _shop.length);
      expect(viewModel.isEmpty, isFalse);
    });

    test('sort by price, low to high', () async {
      final ProductsViewModel viewModel = await _loadedShop();

      viewModel.setSortOption(ProductSortOption.priceLowToHigh);

      final List<double> prices = viewModel.products
          .map((Product p) => p.price)
          .toList();
      expect(prices, <double>[129, 899, 1299, 1899]);
    });

    test('sort by price, high to low', () async {
      final ProductsViewModel viewModel = await _loadedShop();

      viewModel.setSortOption(ProductSortOption.priceHighToLow);

      final List<double> prices = viewModel.products
          .map((Product p) => p.price)
          .toList();
      expect(prices, <double>[1899, 1299, 899, 129]);
    });

    test('sort by name, A to Z', () async {
      final ProductsViewModel viewModel = await _loadedShop();

      viewModel.setSortOption(ProductSortOption.nameAscending);

      final List<String> names = viewModel.products
          .map((Product p) => p.name)
          .toList();
      expect(names, <String>[
        'Aurora Headphones',
        'Notebook A5',
        'Redmi Smart Watch',
        'White Sneakers',
      ]);
    });

    test('search and category work together', () async {
      final ProductsViewModel viewModel = await _loadedShop();

      viewModel.setSearchQuery('smart');
      viewModel.selectCategory('Electronics');

      expect(viewModel.products.length, 1);
      expect(viewModel.products.single.name, 'Redmi Smart Watch');
    });

    test('sorting does not change the loaded list', () async {
      final ProductsViewModel viewModel = await _loadedShop();

      viewModel.setSortOption(ProductSortOption.priceLowToHigh);
      viewModel.clearFilters();

      // Still the original order from the repository.
      expect(viewModel.products.first.name, 'Aurora Headphones');
      expect(viewModel.products.length, _shop.length);
    });
  });
}

/// A second, tiny repository: proof that the ViewModel only needs the contract.
class _SingleProductRepository implements ProductRepository {
  @override
  Future<Result<List<Product>>> getProducts() async {
    return const Result<List<Product>>.success(<Product>[
      Product(
        id: 'only-one',
        name: 'Terra Water Bottle',
        price: 189,
        imageUrl: 'https://example.com/3.jpg',
        category: 'Home',
      ),
    ]);
  }
}
