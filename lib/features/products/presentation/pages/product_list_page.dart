import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/product.dart';
import '../bloc/product_list/product_list_bloc.dart';
import '../bloc/product_list/product_list_event.dart';
import '../bloc/product_list/product_list_state.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid_shimmer.dart';

/// Main screen showing the searchable, paginated 2-column product grid.
class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key, this.onProductTap});

  /// Navigation callback invoked when a product card is tapped.
  final void Function(BuildContext context, Product product)? onProductTap;

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Triggers pagination when the user scrolls within 250px of the bottom.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - 250) {
      context.read<ProductListBloc>().add(const LoadMoreProducts());
    }
  }

  /// Waits 400ms after the user stops typing before firing a search request.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<ProductListBloc>().add(SearchProducts(value));
    });
  }

  /// Switches the app bar between title text and search input field.
  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _debounce?.cancel();
        _searchController.clear();
        context.read<ProductListBloc>().add(const SearchProducts(''));
      }
    });
  }

  /// Delegates navigation to the router callback passed from [AppRouter].
  void _openProductDetail(BuildContext context, Product product) {
    widget.onProductTap?.call(context, product);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: AppStrings.searchProductsHint,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: _onSearchChanged,
              )
            : const Text(AppStrings.productListTitle),
        actions: [
          IconButton(
            tooltip: _isSearching
                ? AppStrings.closeSearchTooltip
                : AppStrings.searchTooltip,
            onPressed: _toggleSearch,
            icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded),
          ),
        ],
      ),
      // Listen to ProductListBloc and rebuild whenever state changes.
      body: BlocBuilder<ProductListBloc, ProductListState>(
        builder: (context, state) {
          return _buildBody(context, state);
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProductListState state) {
    switch (state.status) {
      case ProductListStatus.initial:
      case ProductListStatus.loading:
        return const ProductGridShimmer();

      case ProductListStatus.empty:
        final isSearchActive = state.searchQuery.isNotEmpty;
        return EmptyStateView(
          title: AppStrings.noProductsTitle,
          subtitle: AppStrings.noProductsSubtitle,
          actionLabel:
              isSearchActive ? AppStrings.clearSearch : AppStrings.refresh,
          onAction: () {
            if (isSearchActive) {
              setState(() {
                _isSearching = false;
                _searchController.clear();
              });
              context.read<ProductListBloc>().add(const SearchProducts(''));
            } else {
              context.read<ProductListBloc>().add(const LoadProducts());
            }
          },
        );

      case ProductListStatus.error:
        return ErrorStateView(
          title: state.isNetworkError
              ? AppStrings.noInternetConnection
              : AppStrings.somethingWentWrong,
          icon: state.isNetworkError
              ? Icons.wifi_off_rounded
              : Icons.error_outline_rounded,
          message: state.errorMessage ?? AppStrings.unableToLoadProducts,
          onRetry: () =>
              context.read<ProductListBloc>().add(const LoadProducts()),
        );

      case ProductListStatus.loaded:
        return Column(
          children: [
            // Show an offline banner with Retry when displaying cached products.
            if (state.isOffline)
              OfflineBanner(
                onRetry: () => context
                    .read<ProductListBloc>()
                    .add(const LoadProducts(refresh: true)),
              ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      context
                          .read<ProductListBloc>()
                          .add(const LoadProducts(refresh: true));
                    },
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverGrid(
                            gridDelegate:
                                productGridDelegate(constraints.maxWidth),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final product = state.products[index];
                                return ProductCard(
                                  product: product,
                                  onTap: () =>
                                      _openProductDetail(context, product),
                                );
                              },
                              childCount: state.products.length,
                            ),
                          ),
                        ),
                        // Show a bottom spinner only while fetching the next page.
                        if (state.isLoadingMore)
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
    }
  }
}
