import 'package:flutter/foundation.dart';

import '../../core/result/result.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

enum ProductSortOption { none, priceLowToHigh, priceHighToLow, nameAscending }

class ProductsViewModel extends ChangeNotifier {
  ProductsViewModel(this._repository);

  final ProductRepository _repository;

  /// The chip that means "no category filter". One spelling for the whole
  /// class: the chips row, the filter check and clearFilters() all use it.
  static const String allCategories = 'All';

  bool _isLoading = false;
  String? _errorMessage;
  List<Product> _allProducts = <Product>[];

  String _searchQuery = '';
  String _selectedCategory = allCategories;
  ProductSortOption _selectedSortOption = ProductSortOption.none;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ProductSortOption get selectedSortOption => _selectedSortOption;

  /// Returns unique list of categories available in products.
  List<String> get categories {
    final Set<String> categorySet = _allProducts
        .map((Product p) => p.category)
        .toSet();
    return <String>[allCategories, ...categorySet];
  }

  List<Product> get products {
    List<Product> filtered = List<Product>.from(_allProducts);

    // Filter by Category
    if (_selectedCategory != allCategories) {
      filtered = filtered
          .where(
            (Product p) =>
                p.category.toLowerCase() == _selectedCategory.toLowerCase(),
          )
          .toList();
    }

    // Filter by Search Query
    if (_searchQuery.trim().isNotEmpty) {
      final String query = _searchQuery.trim().toLowerCase();
      filtered = filtered
          .where(
            (Product p) =>
                p.name.toLowerCase().contains(query) ||
                p.category.toLowerCase().contains(query),
          )
          .toList();
    }

    // Apply Sorting
    switch (_selectedSortOption) {
      case ProductSortOption.priceLowToHigh:
        filtered.sort((Product a, Product b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.priceHighToLow:
        filtered.sort((Product a, Product b) => b.price.compareTo(a.price));
        break;
      case ProductSortOption.nameAscending:
        filtered.sort(
          (Product a, Product b) =>
              a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case ProductSortOption.none:
        break;
    }

    return List<Product>.unmodifiable(filtered);
  }

  bool get isEmpty => !_isLoading && _errorMessage == null && products.isEmpty;

  bool get hasProducts => products.isNotEmpty;

  /// True when the grid is empty because of a filter, not because the
  /// repository returned nothing.
  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty || _selectedCategory != allCategories;

  Future<void> loadProducts() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final Result<List<Product>> result = await _repository.getProducts();

    if (result.isSuccess) {
      _allProducts = result.data ?? <Product>[];
      _errorMessage = null;
    } else {
      _allProducts = <Product>[];
      _errorMessage = result.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      notifyListeners();
    }
  }

  void selectCategory(String category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      notifyListeners();
    }
  }

  void setSortOption(ProductSortOption sortOption) {
    if (_selectedSortOption != sortOption) {
      _selectedSortOption = sortOption;
      notifyListeners();
    }
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = allCategories;
    _selectedSortOption = ProductSortOption.none;
    notifyListeners();
  }
}
