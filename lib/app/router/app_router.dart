import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../features/products/domain/entities/product.dart';
import '../../features/products/presentation/bloc/product_detail/product_detail_bloc.dart';
import '../../features/products/presentation/bloc/product_detail/product_detail_event.dart';
import '../../features/products/presentation/pages/product_detail_page.dart';
import '../../features/products/presentation/pages/product_list_page.dart';
import '../di/injection_container.dart';

/// Centralized route paths for [GoRouter].
class AppRoutes {
  AppRoutes._();

  static const String productList = '/';
  static const String productDetail = '/products/:id';

  static String productDetailPath(int id) => '/products/$id';
}

/// Centralized [GoRouter] configuration and navigation helpers.
class AppRouter {
  AppRouter._();

  /// Navigates to the product detail screen for [product].
  static Future<void> toProductDetail(BuildContext context, Product product) {
    return context.push<void>(
      AppRoutes.productDetailPath(product.id),
      extra: product,
    );
  }

  /// Creates the application [GoRouter] instance.
  static GoRouter createRouter({
    WidgetBuilder? productListBuilder,
  }) {
    return GoRouter(
      initialLocation: AppRoutes.productList,
      routes: [
        GoRoute(
          path: AppRoutes.productList,
          builder: (context, state) =>
              productListBuilder?.call(context) ??
              const ProductListPage(onProductTap: toProductDetail),
        ),
        GoRoute(
          path: AppRoutes.productDetail,
          builder: (context, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '');
            final extra = state.extra;
            final initialProduct = extra is Product ? extra : null;
            final productId = id ?? initialProduct?.id;

            if (productId == null) {
              return _RouteNotFoundPage(location: state.uri.toString());
            }

            return BlocProvider<ProductDetailBloc>(
              create: (_) => sl<ProductDetailBloc>()
                ..add(
                  LoadProductDetail(
                    productId,
                    initialProduct: initialProduct,
                  ),
                ),
              child: ProductDetailPage(productId: productId),
            );
          },
        ),
      ],
      errorBuilder: (context, state) => _RouteNotFoundPage(
        location: state.uri.toString(),
      ),
    );
  }
}

class _RouteNotFoundPage extends StatelessWidget {
  const _RouteNotFoundPage({this.location});

  final String? location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.pageNotFound)),
      body: Center(
        child: Text('No route defined for ${location ?? 'unknown'}'),
      ),
    );
  }
}
