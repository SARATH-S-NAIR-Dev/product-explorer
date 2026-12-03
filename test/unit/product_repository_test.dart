import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/core/error/exceptions.dart';
import 'package:product_explorer/core/error/failures.dart';
import 'package:product_explorer/core/error/result.dart';
import 'package:product_explorer/features/products/data/datasources/product_local_data_source.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/repositories/product_repository_impl.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';

const _sampleModel = ProductModel(
  id: 1,
  title: 'Essence Mascara',
  description: 'Volumizing mascara',
  category: 'beauty',
  price: 9.99,
  discountPercentage: 10,
  rating: 4.5,
  stock: 50,
  images: [],
  thumbnail: '',
);

const _samplePage = PaginatedProductsModel(
  products: [_sampleModel],
  total: 1,
  skip: 0,
  limit: 20,
);

class _FakeRemote implements ProductRemoteDataSource {
  bool failWithNetwork = false;

  @override
  Future<PaginatedProductsModel> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
  }) async {
    if (failWithNetwork) throw const NetworkException();
    return _samplePage;
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    if (failWithNetwork) throw const NetworkException();
    return _sampleModel;
  }
}

class _FakeLocal implements ProductLocalDataSource {
  PaginatedProductsModel? savedPage;

  @override
  Future<void> cacheProductsPage({
    required PaginatedProductsModel page,
    String? query,
    required int skip,
  }) async {
    savedPage = page;
  }

  @override
  Future<PaginatedProductsModel> getCachedProductsPage({
    String? query,
    required int skip,
  }) async {
    if (savedPage == null) throw const CacheException();
    return savedPage!;
  }

  @override
  Future<void> cacheProductDetail(ProductModel product) async {}

  @override
  Future<ProductModel> getCachedProductDetail(int id) async => _sampleModel;
}

void main() {
  test('returns remote products and saves them when online', () async {
    final local = _FakeLocal();
    final repo = ProductRepositoryImpl(
      remoteDataSource: _FakeRemote(),
      localDataSource: local,
    );

    final result = await repo.getProducts();

    expect(result, isA<Success<PaginatedProducts>>());
    expect((result as Success<PaginatedProducts>).data.isFromCache, isFalse);
    expect(local.savedPage, isNotNull);
  });

  test('falls back to saved products when offline', () async {
    final remote = _FakeRemote()..failWithNetwork = true;
    final local = _FakeLocal()..savedPage = _samplePage;
    final repo = ProductRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
    );

    final result = await repo.getProducts();

    expect(result, isA<Success<PaginatedProducts>>());
    expect((result as Success<PaginatedProducts>).data.isFromCache, isTrue);
  });

  test('returns NetworkFailure when offline with no saved data', () async {
    final remote = _FakeRemote()..failWithNetwork = true;
    final repo = ProductRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: _FakeLocal(),
    );

    final result = await repo.getProducts();

    expect(result, isA<FailureResult<PaginatedProducts>>());
    expect(
      (result as FailureResult<PaginatedProducts>).failure,
      isA<NetworkFailure>(),
    );
  });
}
