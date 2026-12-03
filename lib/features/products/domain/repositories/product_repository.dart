import '../../../../core/error/result.dart';
import '../entities/product.dart';

/// Contract for fetching products from remote or cached sources.
abstract class ProductRepository {
  Future<Result<PaginatedProducts>> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
  });

  Future<Result<Product>> getProductById(int id);
}
