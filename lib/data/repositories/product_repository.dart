import '../../core/result/result.dart';
import '../models/product.dart';

abstract class ProductRepository {
  Future<Result<List<Product>>> getProducts();
}
