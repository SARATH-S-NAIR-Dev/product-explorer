import 'package:equatable/equatable.dart';

import '../../../domain/entities/product.dart';

/// Possible UI states for the product listing screen.
enum ProductListStatus { initial, loading, loaded, empty, error }

/// Immutable state snapshot emitted by [ProductListBloc] to [ProductListPage].
class ProductListState extends Equatable {
  const ProductListState({
    this.status = ProductListStatus.initial,
    this.products = const [],
    this.searchQuery = '',
    this.hasReachedMax = false,
    this.isLoadingMore = false,
    this.isOffline = false,
    this.isNetworkError = false,
    this.errorMessage,
  });

  final ProductListStatus status;
  final List<Product> products;
  final String searchQuery;

  /// True once all available items on the server have been loaded.
  final bool hasReachedMax;

  /// True while fetching the next page at the bottom of the grid.
  final bool isLoadingMore;

  /// True when currently displayed products came from offline cache.
  final bool isOffline;

  /// True when a failure was caused by missing internet / timeout.
  final bool isNetworkError;
  final String? errorMessage;

  /// Returns a modified copy of the state while keeping untouched fields.
  ProductListState copyWith({
    ProductListStatus? status,
    List<Product>? products,
    String? searchQuery,
    bool? hasReachedMax,
    bool? isLoadingMore,
    bool? isOffline,
    bool? isNetworkError,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductListState(
      status: status ?? this.status,
      products: products ?? this.products,
      searchQuery: searchQuery ?? this.searchQuery,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isOffline: isOffline ?? this.isOffline,
      isNetworkError: clearError ? false : (isNetworkError ?? this.isNetworkError),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        products,
        searchQuery,
        hasReachedMax,
        isLoadingMore,
        isOffline,
        isNetworkError,
        errorMessage,
      ];
}
