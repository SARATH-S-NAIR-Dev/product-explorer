/// API configuration and endpoint constants for DummyJSON Products API.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';
  static const int defaultPageSize = 20;
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  static const String productsEndpoint = '/products';
  static const String searchProductsEndpoint = '/products/search';

  static String productDetailEndpoint(int id) => '/products/$id';
}
