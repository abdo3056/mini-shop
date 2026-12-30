import '../../core/result/result.dart';
import '../data_sources/product_data_source.dart';
import '../models/product.dart';
import 'product_repository.dart';

class MockProductRepository implements ProductRepository {
  MockProductRepository(this._dataSource);

  final ProductDataSource _dataSource;

  @override
  Future<Result<List<Product>>> getProducts() async {
    try {
      final List<Product> products = await _dataSource.fetchProducts();
      return Result<List<Product>>.success(products);
    } catch (_) {
      return const Result<List<Product>>.failure(
        'Could not load the products. Please try again.',
      );
    }
  }
}
