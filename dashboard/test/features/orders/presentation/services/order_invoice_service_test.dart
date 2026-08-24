import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/network/models/order_brand_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_customer_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_detail_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_item_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_product_model.dart';
import 'package:labees_dashboard/features/orders/data/models/order_timeline_model.dart';
import 'package:labees_dashboard/features/orders/data/models/shipping_address_model.dart';
import 'package:labees_dashboard/features/orders/presentation/services/order_invoice_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('builds a non-empty QAR invoice from an order snapshot', () async {
    final order = OrderDetailModel(
      id: 'order-1',
      trackingId: 'LB-1001',
      status: OrderStatus.pending,
      subtotal: 120,
      shippingCost: 20,
      total: 140,
      brand: const OrderBrandModel(id: 'brand-1', name: 'Huda Salem'),
      customer: const OrderCustomerModel(
        id: 'customer-1',
        fullName: 'Ahmed Customer',
        email: 'ahmed@example.com',
        phone: '+97450000000',
      ),
      shippingAddress: const ShippingAddressModel(
        fullName: 'Ahmed Customer',
        street: 'Al Sadd Street',
        city: 'Doha',
        country: 'Qatar',
      ),
      items: const [
        OrderItemModel(
          product: OrderProductModel(id: 'product-1', name: 'Abaya'),
          quantity: 1,
          priceAtPurchase: 120,
          lineTotal: 120,
        ),
      ],
      timeline: [
        OrderTimelineModel(
          status: OrderStatus.pending,
          timestamp: DateTime(2026),
        ),
      ],
      createdAt: DateTime(2026, 7, 14, 12),
      updatedAt: DateTime(2026, 7, 14, 12),
    );

    final bytes = await OrderInvoiceService.build(order);

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
