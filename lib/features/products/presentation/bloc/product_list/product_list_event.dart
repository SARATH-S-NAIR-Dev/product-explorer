import 'package:equatable/equatable.dart';

/// Base class for all events sent from the UI to [ProductListBloc].
sealed class ProductListEvent extends Equatable {
  const ProductListEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the first page of products (set [refresh] true on pull-to-refresh).
final class LoadProducts extends ProductListEvent {
  const LoadProducts({this.refresh = false});

  final bool refresh;

  @override
  List<Object?> get props => [refresh];
}

/// Loads the next page when the user scrolls near the bottom of the list.
final class LoadMoreProducts extends ProductListEvent {
  const LoadMoreProducts();
}

/// Filters products using the entered search [query] (empty string clears search).
final class SearchProducts extends ProductListEvent {
  const SearchProducts(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
