import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Use case that loads a paginated or searched list of products.
class GetProducts {
  const GetProducts(this._repository);

  final ProductRepository _repository;

  /// Callable method so the BLoC can invoke `getProducts(params)`.
  Future<Result<PaginatedProducts>> call(GetProductsParams params) {
    return _repository.getProducts(
      limit: params.limit,
      skip: params.skip,
      query: params.query,
    );
  }
}

/// Input parameters for [GetProducts].
class GetProductsParams extends Equatable {
  const GetProductsParams({
    this.limit = 20,
    this.skip = 0,
    this.query,
  });

  final int limit;
  final int skip;
  final String? query;

  @override
  List<Object?> get props => [limit, skip, query];
}
