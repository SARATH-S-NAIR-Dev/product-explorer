import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/dio_client.dart';
import '../../core/storage/local_storage_client.dart';
import '../../features/products/data/datasources/product_local_data_source.dart';
import '../../features/products/data/datasources/product_remote_data_source.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/domain/usecases/get_product_detail.dart';
import '../../features/products/domain/usecases/get_products.dart';
import '../../features/products/presentation/bloc/product_detail/product_detail_bloc.dart';
import '../../features/products/presentation/bloc/product_list/product_list_bloc.dart';

/// Global GetIt service locator ("toolbox") used to wire dependencies.
final sl = GetIt.instance;

/// Initializes all core and feature dependencies before the UI launches.
Future<void> initDependencies() async {
  await _registerCore();
  _registerProducts();
}

/// Registers shared infrastructure singletons (storage and HTTP client).
Future<void> _registerCore() async {
  // SharedPreferences opens asynchronously from device storage.
  final prefs = await SharedPreferences.getInstance();
  sl
    ..registerLazySingleton<SharedPreferences>(() => prefs)
    ..registerLazySingleton<LocalStorageClient>(
      () => LocalStorageClient(sl<SharedPreferences>()),
    )
    ..registerLazySingleton<DioClient>(DioClient.new);
}

/// Registers the products feature from data layer up to presentation BLoCs.
void _registerProducts() {
  sl
    // Data sources: talk directly to the API and local storage.
    ..registerLazySingleton<ProductRemoteDataSource>(
      () => ProductRemoteDataSourceImpl(sl<DioClient>()),
    )
    ..registerLazySingleton<ProductLocalDataSource>(
      () => ProductLocalDataSourceImpl(sl<LocalStorageClient>()),
    )
    // Repository: decides between remote API and local cache fallback.
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(
        remoteDataSource: sl<ProductRemoteDataSource>(),
        localDataSource: sl<ProductLocalDataSource>(),
      ),
    )
    // Use cases: single-purpose actions called by BLoCs.
    ..registerLazySingleton(() => GetProducts(sl<ProductRepository>()))
    ..registerLazySingleton(() => GetProductDetail(sl<ProductRepository>()))
    // BLoCs: registered as factories so each screen/provider gets a fresh one.
    ..registerFactory(
      () => ProductListBloc(getProducts: sl<GetProducts>()),
    )
    ..registerFactory(
      () => ProductDetailBloc(getProductDetail: sl<GetProductDetail>()),
    );
}
