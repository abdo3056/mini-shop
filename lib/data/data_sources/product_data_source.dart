import '../models/product.dart';
abstract class ProductDataSource {
  Future<List<Product>> fetchProducts();
}
