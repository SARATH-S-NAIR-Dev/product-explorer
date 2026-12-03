import 'package:equatable/equatable.dart';

import '../../../domain/entities/product.dart';

/// Base class for all events sent to [ProductDetailBloc].
sealed class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Requests details for [productId], optionally showing [initialProduct]
/// immediately while fresh data loads in the background.
final class LoadProductDetail extends ProductDetailEvent {
  const LoadProductDetail(this.productId, {this.initialProduct});

  final int productId;
  final Product? initialProduct;

  @override
  List<Object?> get props => [productId, initialProduct];
}
