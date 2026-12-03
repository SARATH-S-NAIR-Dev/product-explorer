import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_data_source.dart';
import '../datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({
    required this._remoteDataSource,
    required this._localDataSource,
  });

  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;

  @override
  Future<Result<PaginatedProducts>> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
  }) async {
    try {
      final remotePage = await _remoteDataSource.getProducts(
        limit: limit,
        skip: skip,
        query: query,
      );
      await _localDataSource.cacheProductsPage(
        page: remotePage,
        query: query,
        skip: skip,
      );
      return Success(remotePage.toEntity());
    } on NetworkException catch (e) {
      try {
        final cached = await _localDataSource.getCachedProductsPage(
          query: query,
          skip: skip,
        );
        return Success(cached.toEntity(isFromCache: true));
      } on CacheException {
        return FailureResult(NetworkFailure(e.message));
      }
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<Product>> getProductById(int id) async {
    try {
      final remoteProduct = await _remoteDataSource.getProductById(id);
      await _localDataSource.cacheProductDetail(remoteProduct);
      return Success(remoteProduct.toEntity());
    } on NetworkException catch (e) {
      try {
        final cached = await _localDataSource.getCachedProductDetail(id);
        return Success(cached.toEntity());
      } on CacheException {
        return FailureResult(NetworkFailure(e.message));
      }
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    }
  }
}
