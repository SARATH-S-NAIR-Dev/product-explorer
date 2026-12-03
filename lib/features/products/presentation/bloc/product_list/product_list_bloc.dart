import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/api_constants.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/error/result.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/usecases/get_products.dart';
import 'product_list_event.dart';
import 'product_list_state.dart';

/// Manages loading, searching, refreshing, and paginating the product list.
class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc({required this._getProducts})
      : super(const ProductListState()) {
    on<LoadProducts>(_onLoadProducts);
    on<LoadMoreProducts>(_onLoadMoreProducts);
    on<SearchProducts>(_onSearchProducts);
  }

  final GetProducts _getProducts;

  /// Handles initial load and pull-to-refresh.
  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ProductListState> emit,
  ) async {
    // Keep existing items visible during pull-to-refresh; show shimmer otherwise.
    if (!event.refresh || state.status != ProductListStatus.loaded) {
      emit(state.copyWith(
        status: ProductListStatus.loading,
        clearError: true,
      ));
    }

    await _fetchFirstPage(emit);
  }

  /// Handles search queries entered by the user.
  Future<void> _onSearchProducts(
    SearchProducts event,
    Emitter<ProductListState> emit,
  ) async {
    final normalized = event.query.trim();
    // Skip duplicate fetch if the same query is already loaded.
    if (normalized == state.searchQuery &&
        state.status == ProductListStatus.loaded) {
      return;
    }

    emit(state.copyWith(
      status: ProductListStatus.loading,
      searchQuery: normalized,
      clearError: true,
    ));

    await _fetchFirstPage(emit);
  }

  /// Appends the next page of products when scrolling near the bottom.
  Future<void> _onLoadMoreProducts(
    LoadMoreProducts event,
    Emitter<ProductListState> emit,
  ) async {
    // Ignore if not loaded, already at the end, or another page is in flight.
    if (state.status != ProductListStatus.loaded ||
        state.hasReachedMax ||
        state.isLoadingMore) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true));

    final result = await _getProducts(
      GetProductsParams(
        limit: ApiConstants.defaultPageSize,
        skip: state.products.length,
        query: state.searchQuery,
      ),
    );

    switch (result) {
      case Success<PaginatedProducts>(:final data):
        final combined = List<Product>.of(state.products)..addAll(data.products);
        emit(state.copyWith(
          products: combined,
          hasReachedMax: !data.hasMore || data.products.isEmpty,
          isLoadingMore: false,
          isOffline: data.isFromCache,
        ));
      case FailureResult<PaginatedProducts>():
        // Stop the bottom spinner without wiping already loaded products.
        emit(state.copyWith(isLoadingMore: false));
    }
  }

  /// Shared helper to fetch page 0 for either normal browsing or search.
  Future<void> _fetchFirstPage(Emitter<ProductListState> emit) async {
    final result = await _getProducts(
      GetProductsParams(
        limit: ApiConstants.defaultPageSize,
        skip: 0,
        query: state.searchQuery,
      ),
    );

    switch (result) {
      case Success<PaginatedProducts>(:final data):
        if (data.products.isEmpty) {
          emit(state.copyWith(
            status: ProductListStatus.empty,
            products: const [],
            hasReachedMax: true,
            isLoadingMore: false,
            isOffline: data.isFromCache,
            clearError: true,
          ));
        } else {
          emit(state.copyWith(
            status: ProductListStatus.loaded,
            products: data.products,
            hasReachedMax: !data.hasMore,
            isLoadingMore: false,
            isOffline: data.isFromCache,
            clearError: true,
          ));
        }
      case FailureResult<PaginatedProducts>(:final failure):
        emit(state.copyWith(
          status: ProductListStatus.error,
          isLoadingMore: false,
          isNetworkError: failure is NetworkFailure,
          errorMessage: failure.message,
        ));
    }
  }
}
