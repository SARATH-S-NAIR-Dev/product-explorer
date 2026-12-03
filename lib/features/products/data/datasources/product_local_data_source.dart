import '../../../../core/storage/local_storage_client.dart';
import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<void> cacheProductsPage({
    required PaginatedProductsModel page,
    String? query,
    required int skip,
  });

  Future<PaginatedProductsModel> getCachedProductsPage({
    String? query,
    required int skip,
  });

  Future<void> cacheProductDetail(ProductModel product);

  Future<ProductModel> getCachedProductDetail(int id);
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  const ProductLocalDataSourceImpl(this._storage);

  final LocalStorageClient _storage;

  String _productsPageKey({String? query, required int skip}) {
    final q = (query == null || query.trim().isEmpty)
        ? ''
        : query.trim().toLowerCase();
    return 'cached_products_${q}_$skip';
  }

  String _productDetailKey(int id) => 'cached_product_$id';

  @override
  Future<void> cacheProductsPage({
    required PaginatedProductsModel page,
    String? query,
    required int skip,
  }) async {
    await _storage.writeJson(
      _productsPageKey(query: query, skip: skip),
      page.toJson(),
    );

    for (final product in page.products) {
      await cacheProductDetail(product);
    }
  }

  @override
  Future<PaginatedProductsModel> getCachedProductsPage({
    String? query,
    required int skip,
  }) async {
    final json = _storage.readJson(
      _productsPageKey(query: query, skip: skip),
    );
    return PaginatedProductsModel.fromJson(json);
  }

  @override
  Future<void> cacheProductDetail(ProductModel product) async {
    await _storage.writeJson(
      _productDetailKey(product.id),
      product.toJson(),
    );
  }

  @override
  Future<ProductModel> getCachedProductDetail(int id) async {
    final json = _storage.readJson(_productDetailKey(id));
    return ProductModel.fromJson(json);
  }
}
