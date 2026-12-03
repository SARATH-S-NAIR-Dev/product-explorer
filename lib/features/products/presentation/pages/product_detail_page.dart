import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/product.dart';
import '../bloc/product_detail/product_detail_bloc.dart';
import '../bloc/product_detail/product_detail_event.dart';
import '../bloc/product_detail/product_detail_state.dart';
import '../widgets/image_gallery.dart';
import '../widgets/product_info_section.dart';

/// Detail screen showing product gallery, pricing, description, and info.
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, this.productId});

  /// Optional ID used for retry when no initial product was supplied.
  final int? productId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.productDetailsTitle),
      ),
      body: BlocBuilder<ProductDetailBloc, ProductDetailState>(
        builder: (context, state) {
          switch (state.status) {
            case ProductDetailStatus.initial:
            case ProductDetailStatus.loading:
              return const Center(child: CircularProgressIndicator());

            case ProductDetailStatus.error:
              return ErrorStateView(
                title: state.isNetworkError
                    ? AppStrings.noInternetConnection
                    : AppStrings.somethingWentWrong,
                icon: state.isNetworkError
                    ? Icons.wifi_off_rounded
                    : Icons.error_outline_rounded,
                message: state.errorMessage ??
                    AppStrings.unableToLoadProductDetails,
                onRetry: () {
                  final id = productId ?? state.product?.id;
                  if (id != null) {
                    context
                        .read<ProductDetailBloc>()
                        .add(LoadProductDetail(id));
                  }
                },
              );

            case ProductDetailStatus.loaded:
              return Column(
                children: [
                  if (state.isOffline)
                    OfflineBanner(
                      onRetry: () {
                        final id = productId ?? state.product?.id;
                        if (id != null) {
                          context.read<ProductDetailBloc>().add(
                                LoadProductDetail(
                                  id,
                                  initialProduct: state.product,
                                ),
                              );
                        }
                      },
                    ),
                  Expanded(
                    child: _ResponsiveDetailBody(product: state.product!),
                  ),
                ],
              );
          }
        },
      ),
    );
  }
}

/// Switches between side-by-side layout on wide screens and stacked layout
/// on narrow mobile screens.
class _ResponsiveDetailBody extends StatelessWidget {
  const _ResponsiveDetailBody({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;

        if (isWide) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: ImageGallery(
                        productId: product.id,
                        images: product.galleryImages,
                        height: (screenHeight * 0.65).clamp(280.0, 460.0),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 6,
                      child: SingleChildScrollView(
                        child: ProductInfoSection(product: product),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final galleryHeight = (screenHeight * 0.36).clamp(220.0, 340.0);
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ImageGallery(
                productId: product.id,
                images: product.galleryImages,
                height: galleryHeight,
              ),
              ProductInfoSection(product: product),
            ],
          ),
        );
      },
    );
  }
}
