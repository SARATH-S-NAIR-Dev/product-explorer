import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/core/error/failures.dart';
import 'package:product_explorer/core/error/result.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/domain/usecases/get_product_detail.dart';
import 'package:product_explorer/features/products/domain/usecases/get_products.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_detail/product_detail_bloc.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_detail/product_detail_event.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_detail/product_detail_state.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_list/product_list_bloc.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_list/product_list_event.dart';
import 'package:product_explorer/features/products/presentation/bloc/product_list/product_list_state.dart';

const _product = Product(
  id: 1,
  title: 'Essence Mascara',
  description: 'Volumizing mascara',
  category: 'beauty',
  price: 9.99,
  discountPercentage: 10,
  rating: 4.5,
  stock: 50,
  images: [],
  thumbnail: '',
);

class _FakeRepo implements ProductRepository {
  bool returnEmpty = false;
  bool fail = false;

  @override
  Future<Result<PaginatedProducts>> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
  }) async {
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
  test('ProductListBloc loads products', () async {
    final bloc = ProductListBloc(getProducts: GetProducts(_FakeRepo()));
    bloc.add(const LoadProducts());
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, ProductListStatus.loaded);
    expect(bloc.state.products.length, 1);
    await bloc.close();
  });

  test('ProductListBloc emits empty when no products match', () async {
    final repo = _FakeRepo()..returnEmpty = true;
    final bloc = ProductListBloc(getProducts: GetProducts(repo));
    bloc.add(const SearchProducts('xyz'));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, ProductListStatus.empty);
    await bloc.close();
  });

  test('ProductListBloc emits network error and recovers on retry', () async {
    final repo = _FakeRepo()..fail = true;
    final bloc = ProductListBloc(getProducts: GetProducts(repo));

    bloc.add(const LoadProducts());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.status, ProductListStatus.error);
    expect(bloc.state.isNetworkError, isTrue);

    repo.fail = false;
    bloc.add(const LoadProducts());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.status, ProductListStatus.loaded);
    await bloc.close();
  });

  test('ProductDetailBloc loads product by id', () async {
    final bloc = ProductDetailBloc(
      getProductDetail: GetProductDetail(_FakeRepo()),
    );
    bloc.add(const LoadProductDetail(1));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, ProductDetailStatus.loaded);
    expect(bloc.state.product?.id, 1);
    await bloc.close();
  });
}
