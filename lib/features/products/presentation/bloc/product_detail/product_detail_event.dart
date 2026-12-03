import 'package:equatable/equatable.dart';

import '../../../domain/entities/product.dart';

sealed class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

final class LoadProductDetail extends ProductDetailEvent {
  const LoadProductDetail(this.productId, {this.initialProduct});

  final int productId;
  final Product? initialProduct;

  @override
  List<Object?> get props => [productId, initialProduct];
}
