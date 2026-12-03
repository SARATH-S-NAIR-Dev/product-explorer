import '../../../../core/error/result.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Use case that fetches full details for a single product ID.
class GetProductDetail {
  const GetProductDetail(this._repository);

  final ProductRepository _repository;

  /// Callable method so the BLoC can invoke `getProductDetail(id)`.
  Future<Result<Product>> call(int id) {
    return _repository.getProductById(id);
  }
}
