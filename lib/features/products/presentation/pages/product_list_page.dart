import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/product.dart';
import '../bloc/product_list/product_list_bloc.dart';
import '../bloc/product_list/product_list_event.dart';
import '../bloc/product_list/product_list_state.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid_shimmer.dart';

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

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - 250) {
      context.read<ProductListBloc>().add(const LoadMoreProducts());
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<ProductListBloc>().add(SearchProducts(value));
    });
  }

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
            if (state.isOffline)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                color: AppTheme.warningBannerBackground,
                child: Row(
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 16,
                      color: AppTheme.warningBannerForeground,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        AppStrings.noInternetConnection,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.warningBannerForeground,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context
                          .read<ProductListBloc>()
                          .add(const LoadProducts(refresh: true)),
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.warningBannerForeground,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        AppStrings.retry,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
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
