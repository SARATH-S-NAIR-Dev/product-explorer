import 'package:equatable/equatable.dart';

import '../../../../core/error/result.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProducts {
  const GetProducts(this._repository);

  final ProductRepository _repository;

  Future<Result<PaginatedProducts>> call(GetProductsParams params) {
    return _repository.getProducts(
      limit: params.limit,
      skip: params.skip,
      query: params.query,
    );
  }
}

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
