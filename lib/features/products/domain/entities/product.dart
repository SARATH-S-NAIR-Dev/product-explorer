import 'package:equatable/equatable.dart';

/// Domain entity representing a product from the catalogue.
class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.images,
    required this.thumbnail,
    this.tags = const [],
    this.brand,
    this.sku,
    this.weight,
    this.dimensions,
    this.warrantyInformation,
    this.shippingInformation,
    this.availabilityStatus,
    this.reviews = const [],
    this.returnPolicy,
    this.minimumOrderQuantity,
    this.isFromCache = false,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final List<String> tags;
  final String? brand;
  final String? sku;
  final double? weight;
  final ProductDimensions? dimensions;
  final String? warrantyInformation;
  final String? shippingInformation;
  final String? availabilityStatus;
  final List<ProductReview> reviews;
  final String? returnPolicy;
  final int? minimumOrderQuantity;
  final List<String> images;
  final String thumbnail;

  /// True when loaded from offline local cache rather than the live API.
  final bool isFromCache;

  /// Pre-discount price calculated from [price] and [discountPercentage].
  double? get originalPrice {
    if (discountPercentage <= 0 || discountPercentage >= 100) return null;
    return price / (1 - (discountPercentage / 100));
  }

  /// Returns product gallery images, falling back to [thumbnail] if empty.
  List<String> get galleryImages {
    if (images.isNotEmpty) return images;
    if (thumbnail.isNotEmpty) return [thumbnail];
    return const [];
  }

  /// Formats slug categories like `mens-shirts` into `Mens Shirts`.
  String get formattedCategory {
    if (category.isEmpty) return '';
    return category
        .split('-')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        price,
        discountPercentage,
        rating,
        stock,
        tags,
        brand,
        sku,
        weight,
        dimensions,
        warrantyInformation,
        shippingInformation,
        availabilityStatus,
        reviews,
        returnPolicy,
        minimumOrderQuantity,
        images,
        thumbnail,
        isFromCache,
      ];
}

/// Physical dimensions of a product in the domain layer.
class ProductDimensions extends Equatable {
  const ProductDimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  final double width;
  final double height;
  final double depth;

  @override
  List<Object?> get props => [width, height, depth];
}

/// Customer review attached to a [Product].
class ProductReview extends Equatable {
  const ProductReview({
    required this.rating,
    required this.comment,
    required this.date,
    required this.reviewerName,
    this.reviewerEmail,
  });

  final int rating;
  final String comment;
  final DateTime? date;
  final String reviewerName;
  final String? reviewerEmail;

  @override
  List<Object?> get props => [rating, comment, date, reviewerName, reviewerEmail];
}

/// Page of products returned by list/search calls, plus cache status.
class PaginatedProducts extends Equatable {
  const PaginatedProducts({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
    this.isFromCache = false,
  });

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  /// True when data was loaded from local storage instead of the live API.
  final bool isFromCache;

  /// True when the server still has more items beyond the loaded items.
  bool get hasMore => skip + products.length < total;

  @override
  List<Object?> get props => [products, total, skip, limit, isFromCache];
}
