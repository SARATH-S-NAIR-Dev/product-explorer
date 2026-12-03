import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/core/error/result.dart';
import 'package:product_explorer/core/theme/app_theme.dart';
import 'package:product_explorer/core/widgets/state_views.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/domain/usecases/get_product_detail.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_detail/product_detail_bloc.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_detail/product_detail_event.dart';
import 'package:product_explorer/features/products/presentation/pages/product_detail_page.dart';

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

class _FakeDetailRepo implements ProductRepository {
  bool fromCache = false;

  @override
  Future<Result<Product>> getProductById(int id) async => Success(
        Product(
          id: _product.id,
          title: _product.title,
          description: _product.description,
          category: _product.category,
          price: _product.price,
          discountPercentage: _product.discountPercentage,
          rating: _product.rating,
          stock: _product.stock,
          brand: _product.brand,
          warrantyInformation: _product.warrantyInformation,
          availabilityStatus: _product.availabilityStatus,
          images: _product.images,
          thumbnail: _product.thumbnail,
          isFromCache: fromCache,
        ),
      );

  @override
  Future<Result<PaginatedProducts>> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('renders product details when loaded', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProductDetailBloc(
            getProductDetail: GetProductDetail(_FakeDetailRepo()),
          )..add(const LoadProductDetail(1)),
          child: const ProductDetailPage(productId: 1),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Essence Mascara'), findsOneWidget);
    expect(find.text('Beauty'), findsOneWidget);
    expect(find.text('Essence'), findsOneWidget);
    expect(find.text('In Stock (99)'), findsOneWidget);
    expect(find.text('\$9.99'), findsOneWidget);
    expect(find.text('10.5% OFF'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('Long-lasting volumizing mascara.'), findsOneWidget);
    expect(find.text('1 week warranty'), findsOneWidget);
    expect(find.byType(OfflineBanner), findsNothing);
  });

  testWidgets('shows OfflineBanner when loaded from cache and hides on retry',
      (tester) async {
    final repo = _FakeDetailRepo()..fromCache = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider(
          create: (_) => ProductDetailBloc(
            getProductDetail: GetProductDetail(repo),
          )..add(const LoadProductDetail(1)),
          child: const ProductDetailPage(productId: 1),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.text('No internet connection'), findsOneWidget);

    repo.fromCache = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(OfflineBanner), findsNothing);
  });
}
