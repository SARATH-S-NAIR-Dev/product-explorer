import 'package:equatable/equatable.dart';

import '../../../domain/entities/product.dart';

/// Possible UI states for the product detail screen.
enum ProductDetailStatus { initial, loading, loaded, error }

/// Immutable state snapshot emitted by [ProductDetailBloc].
class ProductDetailState extends Equatable {
  const ProductDetailState({
    this.status = ProductDetailStatus.initial,
    this.product,
    this.isOffline = false,
    this.isNetworkError = false,
    this.errorMessage,
  });

  final ProductDetailStatus status;
  final Product? product;

  /// True when displaying cached/preview data while offline.
  final bool isOffline;
  final bool isNetworkError;
  final String? errorMessage;

  /// Returns a modified copy of the state while keeping untouched fields.
  ProductDetailState copyWith({
    ProductDetailStatus? status,
    Product? product,
    bool? isOffline,
    bool? isNetworkError,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductDetailState(
      status: status ?? this.status,
      product: product ?? this.product,
      isOffline: isOffline ?? this.isOffline,
      isNetworkError: clearError ? false : (isNetworkError ?? this.isNetworkError),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        product,
        isOffline,
        isNetworkError,
        errorMessage,
      ];
}
