import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/error/result.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/usecases/get_product_detail.dart';
import 'product_detail_event.dart';
import 'product_detail_state.dart';

class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  ProductDetailBloc({required this._getProductDetail})
      : super(const ProductDetailState()) {
    on<LoadProductDetail>(_onLoadProductDetail);
  }

  final GetProductDetail _getProductDetail;

  Future<void> _onLoadProductDetail(
    LoadProductDetail event,
    Emitter<ProductDetailState> emit,
  ) async {
    if (event.initialProduct != null) {
      emit(state.copyWith(
        status: ProductDetailStatus.loaded,
        product: event.initialProduct,
        clearError: true,
      ));
    } else {
      emit(state.copyWith(
        status: ProductDetailStatus.loading,
        clearError: true,
      ));
    }

    final result = await _getProductDetail(event.productId);

    switch (result) {
      case Success<Product>(:final data):
        emit(state.copyWith(
          status: ProductDetailStatus.loaded,
          product: data,
          clearError: true,
        ));
      case FailureResult<Product>(:final failure):
        if (state.product == null) {
          emit(state.copyWith(
            status: ProductDetailStatus.error,
            isNetworkError: failure is NetworkFailure,
            errorMessage: failure.message,
          ));
        }
    }
  }
}
