import 'package:equatable/equatable.dart';

sealed class ProductListEvent extends Equatable {
  const ProductListEvent();

  @override
  List<Object?> get props => [];
}

final class LoadProducts extends ProductListEvent {
  const LoadProducts({this.refresh = false});

  final bool refresh;

  @override
  List<Object?> get props => [refresh];
}

final class LoadMoreProducts extends ProductListEvent {
  const LoadMoreProducts();
}

final class SearchProducts extends ProductListEvent {
  const SearchProducts(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
