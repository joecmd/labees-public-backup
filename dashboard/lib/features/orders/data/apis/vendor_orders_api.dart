class VendorOrdersApi {
  static const String vendorOrders = '/brands/{brandId}/orders';
  static const String vendorOrderDetail = '/brands/{brandId}/orders/{orderId}';
  static const String vendorOrderStatus =
      '/brands/{brandId}/orders/{orderId}/status';
  static const String vendorOrderAccept =
      '/brands/{brandId}/orders/{orderId}/accept';
  static const String vendorOrderDecline =
      '/brands/{brandId}/orders/{orderId}/decline';
}
