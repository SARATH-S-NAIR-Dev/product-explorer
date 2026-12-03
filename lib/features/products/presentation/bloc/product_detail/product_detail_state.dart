import 'package:equatable/equatable.dart';

import '../../../domain/entities/product.dart';

enum ProductDetailStatus { initial, loading, loaded, error }

class ProductDetailState extends Equatable {
  const ProductDetailState({
    this.status = ProductDetailStatus.initial,
    this.product,
    this.isNetworkError = false,
    this.errorMessage,
  });

  final ProductDetailStatus status;
  final Product? product;
  final bool isNetworkError;
  final String? errorMessage;

  ProductDetailState copyWith({
    ProductDetailStatus? status,
    Product? product,
    bool? isNetworkError,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductDetailState(
      status: status ?? this.status,
      product: product ?? this.product,
      isNetworkError: clearError ? false : (isNetworkError ?? this.isNetworkError),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, product, isNetworkError, errorMessage];
}
