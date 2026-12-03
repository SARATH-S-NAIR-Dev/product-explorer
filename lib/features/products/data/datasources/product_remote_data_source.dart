import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<PaginatedProductsModel> getProducts({
    int limit = ApiConstants.defaultPageSize,
    int skip = 0,
    String? query,
  });

  Future<ProductModel> getProductById(int id);
}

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
