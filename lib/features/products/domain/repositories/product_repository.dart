import '../../../../core/error/result.dart';
import '../entities/product.dart';

/// Abstract contract defining what product data operations exist.
/// The data layer implements this; BLoCs/use cases depend only on this contract.
abstract class ProductRepository {
  /// Fetches a page of products, optionally filtered by [query].
  Future<Result<PaginatedProducts>> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
  });

  /// Fetches full details for a single product by [id].
  Future<Result<Product>> getProductById(int id);
}
