import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';

void main() {
  test('parses full DummyJSON product', () {
    final model = ProductModel.fromJson({
      'id': 1,
      'title': 'Essence Mascara',
      'description': 'Volumizing mascara',
      'category': 'beauty',
      'price': 9.99,
      'discountPercentage': 10.0,
      'rating': 4.5,
      'stock': 50,
      'brand': 'Essence',
      'warrantyInformation': '1 week warranty',
      'images': ['https://example.com/1.webp'],
      'thumbnail': 'https://example.com/thumb.webp',
    });

    expect(model.id, 1);
    expect(model.title, 'Essence Mascara');
    expect(model.price, 9.99);
    expect(model.brand, 'Essence');
  });

  test('handles missing optional fields safely', () {
    final model = ProductModel.fromJson({
      'id': 2,
      'title': 'Fresh Apple',
      'description': 'Crisp apple',
      'category': 'groceries',
      'price': 1.99,
      'discountPercentage': 0,
      'rating': 4.2,
      'stock': 15,
      'images': <String>[],
      'thumbnail': '',
    });

    expect(model.brand, isNull);
    expect(model.toEntity().originalPrice, isNull);
  });
}
