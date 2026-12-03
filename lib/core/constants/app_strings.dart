/// Centralized user-facing and error string constants for the application.
class AppStrings {
  AppStrings._();

  // App & Routing
  static const String appTitle = 'Product Explorer';
  static const String pageNotFound = 'Page Not Found';

  // Product Listing
  static const String productListTitle = 'Product Explorer';
  static const String searchProductsHint = 'Search products...';
  static const String searchTooltip = 'Search products';
  static const String closeSearchTooltip = 'Close search';
  static const String clearSearch = 'Clear Search';
  static const String noProductsTitle = 'No products found';
  static const String noProductsSubtitle = 'No products are currently available.';
  static const String refresh = 'Refresh';
  static const String unableToLoadProducts = 'Unable to load products.';
  static const String noInternetConnection = 'No internet connection';

  // Product Details
  static const String productDetailsTitle = 'Product Details';
  static const String unableToLoadProductDetails =
      'Unable to load product details.';
  static const String description = 'Description';
  static const String productDetailsSectionTitle = 'Product Details';
  static const String outOfStock = 'Out of Stock';
  static const String inStock = 'In Stock';
  static const String off = 'OFF';
  static const String warranty = 'Warranty';
  static const String shipping = 'Shipping';
  static const String returnPolicy = 'Return Policy';

  // Common States & Errors
  static const String somethingWentWrong = 'Something went wrong';
  static const String retry = 'Retry';
  static const String networkConnectionError =
      'Unable to connect. Please check your internet connection.';
  static const String networkFailureMessage =
      'No internet connection. Please check your network and try again.';
  static const String noSavedData = 'No saved data available.';
  static const String unableToLoadSavedData = 'Unable to load saved data.';
  static const String notFoundError = 'The requested item could not be found.';
  static const String serverError =
      'Unable to load data right now. Please try again later.';
  static const String requestCancelled =
      'Request was cancelled. Please try again.';
}
