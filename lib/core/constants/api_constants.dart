/// API configuration and endpoint constants for the DummyJSON Products API.
class ApiConstants {
  ApiConstants._();

  // Base server URL and default pagination/timeout settings.
  static const String baseUrl = 'https://dummyjson.com';
  static const int defaultPageSize = 20;
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  // Relative REST endpoint paths appended to [baseUrl].
  static const String productsEndpoint = '/products';
  static const String searchProductsEndpoint = '/products/search';

  /// Returns the endpoint path for fetching a single product by [id].
  static String productDetailEndpoint(int id) => '/products/$id';
}
