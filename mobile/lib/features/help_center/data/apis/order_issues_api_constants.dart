class OrderIssuesApiConstants {
  static const String getOrderDetails = '/orders/{orderId}';
  static const String uploadImage = '/uploads/images';
  static const String getOrderIssues = '/orders/{orderId}/issues';
  static const String reportMissingItem = '/orders/{orderId}/issues/missing-item';
  static const String reportWrongItem = '/orders/{orderId}/issues/wrong-item';
  static const String cancelOrder = '/orders/{orderId}/cancel';
  static const String reportLateOrder = '/orders/{orderId}/issues/late-order';
  static const String reportDamagedItem = '/orders/{orderId}/issues/damaged-item';
}
