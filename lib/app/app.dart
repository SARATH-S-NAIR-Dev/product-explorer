import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../features/products/presentation/bloc/product_list/product_list_bloc.dart';
import '../features/products/presentation/bloc/product_list/product_list_event.dart';
import 'di/injection_container.dart';
import 'router/app_router.dart';

/// Root widget that configures global BLoC state, Material theme, and routing.
class ProductExplorerApp extends StatefulWidget {
  const ProductExplorerApp({super.key});

  @override
  State<ProductExplorerApp> createState() => _ProductExplorerAppState();
}

class _ProductExplorerAppState extends State<ProductExplorerApp> {
  // Create the GoRouter once in State so rebuilds don't reset navigation history.
  late final GoRouter _router = AppRouter.createRouter();

  @override
  void dispose() {
    // Clean up the router when the root widget is disposed.
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Provide ProductListBloc at the root so product list state stays alive
    // when navigating to the detail screen and returning.
    return BlocProvider<ProductListBloc>(
      create: (_) => sl<ProductListBloc>()..add(const LoadProducts()),
      child: MaterialApp.router(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}
