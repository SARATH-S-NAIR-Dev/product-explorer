# Product Explorer

A Flutter mobile application for browsing products and viewing detailed product information powered by the [DummyJSON Products API](https://dummyjson.com/docs/products). Built with **Clean Architecture**, **BLoC**, **Dio**, and **offline caching**.

---

## Features

- **Product Listing**
  - Responsive 2-column grid displaying thumbnail image, category, title, price, discount badge, and rating.
  - Debounced product search via the app bar.
  - Infinite scroll pagination (`limit=20`) and pull-to-refresh.
  - Dedicated **Loading** (shimmer skeleton), **Empty**, and **Error** (with Retry) states.
- **Product Details**
  - Smooth `Hero` transition into a swipeable multi-image gallery with page indicators.
  - Displays title, brand, category, availability & stock count, price, original price strikethrough, discount percentage, rating, description, and key product info (warranty, shipping, return policy).
- **Offline Support**
  - Previously fetched product lists and product details are cached locally via `SharedPreferences` (plus image disk caching via `cached_network_image`).
  - When network requests fail due to connectivity issues, the app serves previously fetched product data and notifies the user with a `"No internet connection"` banner.

---

## Architecture Overview

The project follows **Clean Architecture** with feature-first organization under `lib/`:

```text
lib/
├── main.dart           # Entry point initializing DI and launching ProductExplorerApp
├── app/                # Application shell & composition root
│   ├── app.dart        # Root ProductExplorerApp (BlocProvider & MaterialApp.router)
│   ├── di/             # GetIt service locator & dependency registration
│   └── router/         # Centralized GoRouter configuration & routes
├── core/
│   ├── constants/      # ApiConstants & AppStrings (API config + UI/error text)
│   ├── error/          # AppException, Failure, and Dart 3 Result<T>
│   ├── network/        # DioClient wrapping Dio & error mapping
│   ├── storage/        # LocalStorageClient wrapping SharedPreferences
│   ├── theme/          # Material 3 theme and color tokens
│   └── widgets/        # Reusable UI components (AppNetworkImage, RatingBadge, state views)
└── features/
    └── products/
        ├── domain/     # Pure Dart entities, repository contract, and use cases
        ├── data/       # JSON models, remote/local data sources, repository impl
        └── presentation/
            ├── bloc/      # ProductListBloc & ProductDetailBloc
            ├── pages/     # ProductListPage & ProductDetailPage
            └── widgets/   # ProductCard, ImageGallery, ProductInfoSection, ProductGridShimmer
```

---

## Tech Stack

- **State Management**: `flutter_bloc`, `equatable`
- **Networking**: `dio`
- **Navigation**: `go_router`
- **Dependency Injection**: `get_it`
- **Offline Storage & Image Caching**: `shared_preferences`, `cached_network_image`
- **Loading UX**: `shimmer`
- **Testing**: `flutter_test`

---

## Getting Started

### Prerequisites

- Flutter SDK (`>= 3.24.0` recommended; developed on Flutter `3.50.1` / Dart `3.14.0`)
- An iOS Simulator, Android Emulator, or connected physical device

### Setup & Run

```bash
# 1. Install dependencies
flutter pub get

# 2. Run the app
flutter run
```

---

## Running Tests

All automated tests run **100% offline** using `flutter_test` and simple fake classes (no live API calls required):

```bash
flutter test
```

The test suite covers:
- **Unit Tests (`test/unit/`)**:
  - `product_model_test.dart`: JSON parsing and missing optional fields.
  - `product_repository_test.dart`: Online caching, offline fallback, and failure handling.
  - `product_bloc_test.dart`: `ProductListBloc` and `ProductDetailBloc` states and retry.
- **Widget Tests (`test/widget/`)**:
  - `product_list_page_test.dart`: Loading shimmer, empty state, error/retry, product card fields, and navigation.
  - `product_detail_page_test.dart`: Rendering product details (brand, category, stock, price, discount, rating, description, warranty).

---

## Screenshots

| Product Listing | Product Details |
| :---: | :---: |
| ![Product Listing](screenshots/product_listing.png) | ![Product Details](screenshots/product_details.png) |
