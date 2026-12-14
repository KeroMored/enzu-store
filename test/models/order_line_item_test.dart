import 'package:flutter_test/flutter_test.dart';
import 'package:ecomerce/data/models/order_line_item_model.dart';

void main() {
  group('OrderLineItemModel - Historical Cost Preservation', () {
    test('Preserves unitCost at order creation time', () {
      final item = OrderLineItemModel(
        productId: 'PROD-001',
        productName: 'Test Product',
        quantity: 2,
        unitPrice: 100.0,
        unitCost: 60.0,
      );

      // Cost is preserved even if product cost changes later
      expect(item.unitCost, 60.0);
      expect(item.lineTotal, 200.0); // 2 × 100
      expect(item.profit, 80.0); // (100 - 60) × 2
    });

    test('Calculates line total correctly', () {
      final item = OrderLineItemModel(
        productId: 'PROD-001',
        productName: 'Test Product',
        quantity: 3,
        unitPrice: 150.0,
        unitCost: 90.0,
      );

      expect(item.lineTotal, 450.0); // 3 × 150
      expect(item.profit, 180.0); // (150 - 90) × 3
    });

    test('Calculates discount total correctly', () {
      final item = OrderLineItemModel(
        productId: 'PROD-001',
        productName: 'Test Product',
        quantity: 3,
        unitPrice: 100.0,
        unitCost: 60.0,
        discount: 10.0,
      );

      expect(item.lineTotal, 300.0);
      expect(item.discountTotal, 30.0); // 3 × 10
      expect(item.profit, 120.0); // (100 - 60) × 3
    });

    test('Handles zero discount', () {
      final item = OrderLineItemModel(
        productId: 'PROD-001',
        productName: 'Test Product',
        quantity: 2,
        unitPrice: 100.0,
        unitCost: 60.0,
      );

      expect(item.discountTotal, 0.0);
    });

    test('Serializes to JSON correctly', () {
      final item = OrderLineItemModel(
        productId: 'PROD-001',
        productName: 'Test Product',
        quantity: 2,
        unitPrice: 100.0,
        unitCost: 60.0,
        imageUrl: 'https://example.com/image.jpg',
      );

      final json = item.toJson();

      expect(json['productId'], 'PROD-001');
      expect(json['productName'], 'Test Product');
      expect(json['quantity'], 2);
      expect(json['unitPrice'], 100.0);
      expect(json['unitCost'], 60.0);
      expect(json['imageUrl'], 'https://example.com/image.jpg');
    });

    test('Deserializes from JSON correctly', () {
      final json = {
        'productId': 'PROD-001',
        'productName': 'Test Product',
        'productNameAr': null,
        'sku': null,
        'selectedVariant': null,
        'quantity': 2,
        'unitPrice': 100.0,
        'unitCost': 60.0,
        'imageUrl': 'https://example.com/image.jpg',
        'discount': null,
      };

      final item = OrderLineItemModel.fromJson(json);

      expect(item.productId, 'PROD-001');
      expect(item.productName, 'Test Product');
      expect(item.quantity, 2);
      expect(item.unitPrice, 100.0);
      expect(item.unitCost, 60.0);
      expect(item.imageUrl, 'https://example.com/image.jpg');
    });

    test('Round-trip JSON serialization preserves data', () {
      final original = OrderLineItemModel(
        productId: 'PROD-001',
        productName: 'Test Product',
        quantity: 3,
        unitPrice: 150.50,
        unitCost: 90.25,
        discount: 5.0,
        imageUrl: 'https://example.com/image.jpg',
      );

      final json = original.toJson();
      final reconstructed = OrderLineItemModel.fromJson(json);

      expect(reconstructed.productId, original.productId);
      expect(reconstructed.productName, original.productName);
      expect(reconstructed.quantity, original.quantity);
      expect(reconstructed.unitPrice, original.unitPrice);
      expect(reconstructed.unitCost, original.unitCost);
      expect(reconstructed.discount, original.discount);
      expect(reconstructed.imageUrl, original.imageUrl);
    });

    test('COGS calculation - multiple items with different costs', () {
      final items = [
        OrderLineItemModel(
          productId: 'PROD-001',
          productName: 'Item 1',
          quantity: 2,
          unitPrice: 100.0,
          unitCost: 60.0,
        ),
        OrderLineItemModel(
          productId: 'PROD-002',
          productName: 'Item 2',
          quantity: 1,
          unitPrice: 300.0,
          unitCost: 180.0,
        ),
      ];

      final totalRevenue = items.fold(0.0, (sum, item) => sum + item.lineTotal);
      final totalCOGS = items.fold(0.0, (sum, item) => sum + (item.unitCost * item.quantity));
      final totalProfit = items.fold(0.0, (sum, item) => sum + item.profit);

      expect(totalRevenue, 500.0); // (2×100) + (1×300)
      expect(totalCOGS, 300.0); // (2×60) + (1×180)
      expect(totalProfit, 200.0); // 500 - 300
    });
  });
}
