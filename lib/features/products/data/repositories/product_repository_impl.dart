import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_data_source.dart';
import '../datasources/product_remote_data_source.dart';

/// Repository implementation that coordinates remote API fetches,
/// local caching, offline fallback, and exception-to-[Failure] mapping.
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
      // 1. Try fetching fresh data from the remote API.
      final remotePage = await _remoteDataSource.getProducts(
        limit: limit,
        skip: skip,
        query: query,
      );
      // 2. Save a local copy for offline use, then return Success.
      await _localDataSource.cacheProductsPage(
        page: remotePage,
        query: query,
        skip: skip,
      );
      return Success(remotePage.toEntity());
    } on NetworkException catch (e) {
      // 3. On network failure, try returning previously cached products.
      try {
        final cached = await _localDataSource.getCachedProductsPage(
          query: query,
          skip: skip,
        );
        return Success(cached.toEntity(isFromCache: true));
      } on CacheException {
        // No cache available either — report NetworkFailure to the BLoC.
        return FailureResult(NetworkFailure(e.message));
      }
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    }
  }

  @override
  Future<Result<Product>> getProductById(int id) async {
    try {
      // 1. Fetch fresh product details and update the local cache.
      final remoteProduct = await _remoteDataSource.getProductById(id);
      await _localDataSource.cacheProductDetail(remoteProduct);
      return Success(remoteProduct.toEntity());
    } on NetworkException catch (e) {
      // 2. On network failure, fall back to cached product details if saved.
      try {
        final cached = await _localDataSource.getCachedProductDetail(id);
        return Success(cached.toEntity(isFromCache: true));
      } on CacheException {
        return FailureResult(NetworkFailure(e.message));
      }
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    }
  }
}
