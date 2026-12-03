import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/app/di/injection_container.dart';
import 'package:product_explorer/app/router/app_router.dart';
import 'package:product_explorer/core/error/failures.dart';
import 'package:product_explorer/core/error/result.dart';
import 'package:product_explorer/core/theme/app_theme.dart';
import 'package:product_explorer/core/widgets/state_views.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/domain/usecases/get_product_detail.dart';
import 'package:product_explorer/features/products/domain/usecases/get_products.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_detail/product_detail_bloc.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_list/product_list_bloc.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_list/product_list_event.dart';
import 'package:product_explorer/features/products/presentation/pages/product_detail_page.dart';
import 'package:product_explorer/features/products/presentation/pages/product_list_page.dart';
import 'package:product_explorer/features/products/presentation/widgets/product_grid_shimmer.dart';

const _product = Product(
  id: 1,
  title: 'Essence Mascara',
  description: 'Long-lasting volumizing mascara.',
  category: 'beauty',
  price: 9.99,
  discountPercentage: 10.5,
  rating: 4.5,
  stock: 99,
  brand: 'Essence',
  warrantyInformation: '1 week warranty',
  availabilityStatus: 'In Stock',
  images: [],
  thumbnail: '',
);

class _FakeRepo implements ProductRepository {
  bool returnEmpty = false;
  bool fail = false;
  int calls = 0;

  @override
  Future<Result<PaginatedProducts>> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
  }) async {
    calls++;
    if (fail) return const FailureResult(NetworkFailure('No internet'));
    return Success(
      PaginatedProducts(
        products: returnEmpty ? const [] : const [_product],
        total: returnEmpty ? 0 : 1,
        skip: 0,
        limit: 20,
      ),
    );
  }

  @override
  Future<Result<Product>> getProductById(int id) async =>
      const Success(_product);
}

void main() {
  testWidgets('shows loading shimmer initially', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProductListBloc(getProducts: GetProducts(_FakeRepo())),
          child: const ProductListPage(),
        ),
      ),
    );

    expect(find.byType(ProductGridShimmer), findsOneWidget);
  });

  testWidgets('shows empty state when no products returned', (tester) async {
    final repo = _FakeRepo()..returnEmpty = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProductListBloc(getProducts: GetProducts(repo))
            ..add(const LoadProducts()),
          child: const ProductListPage(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(EmptyStateView), findsOneWidget);
    expect(find.text('No products found'), findsOneWidget);
  });

  testWidgets('shows error and retries on tap', (tester) async {
    final repo = _FakeRepo()..fail = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProductListBloc(getProducts: GetProducts(repo))
            ..add(const LoadProducts()),
          child: const ProductListPage(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('No internet connection'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(repo.calls, 2);
  });

  testWidgets('shows product card and navigates to ProductDetailPage',
      (tester) async {
    final repo = _FakeRepo();
    await sl.reset();
    sl.registerFactory(
      () => ProductDetailBloc(getProductDetail: GetProductDetail(repo)),
    );

    final router = AppRouter.createRouter(
      productListBuilder: (_) => BlocProvider(
        create: (_) =>
            ProductListBloc(getProducts: GetProducts(repo))
              ..add(const LoadProducts()),
        child: const ProductListPage(
          onProductTap: AppRouter.toProductDetail,
        ),
      ),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pump();

    expect(find.text('Essence Mascara'), findsOneWidget);
    expect(find.text('Beauty'), findsOneWidget);
    expect(find.text('\$9.99'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);

    await tester.tap(find.text('Essence Mascara'));
    await tester.pumpAndSettle();

    expect(find.byType(ProductDetailPage), findsOneWidget);
  });
}
