import 'package:equatable/equatable.dart';

import '../../../domain/entities/product.dart';

enum ProductListStatus { initial, loading, loaded, empty, error }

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
  final bool hasReachedMax;
  final bool isLoadingMore;
  final bool isOffline;
  final bool isNetworkError;
  final String? errorMessage;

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
