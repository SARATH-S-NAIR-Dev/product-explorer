import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/product_model.dart';

/// Contract for fetching raw product JSON models from the remote API.
abstract class ProductRemoteDataSource {
  Future<PaginatedProductsModel> getProducts({
    int limit = ApiConstants.defaultPageSize,
    int skip = 0,
    String? query,
  });

  Future<ProductModel> getProductById(int id);
}

/// Remote data source implementation backed by [DioClient].
class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<PaginatedProductsModel> getProducts({
    int limit = ApiConstants.defaultPageSize,
    int skip = 0,
    String? query,
  }) async {
    final trimmedQuery = query?.trim();
    final hasQuery = trimmedQuery != null && trimmedQuery.isNotEmpty;

    // Switch between the search endpoint and standard list endpoint.
    final data = await _dioClient.get(
      hasQuery
          ? ApiConstants.searchProductsEndpoint
          : ApiConstants.productsEndpoint,
      queryParameters: {
        'limit': limit,
        'skip': skip,
        if (hasQuery) 'q': trimmedQuery,
      },
    );
    return PaginatedProductsModel.fromJson(data);
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    final data = await _dioClient.get(ApiConstants.productDetailEndpoint(id));
    return ProductModel.fromJson(data);
  }
}
