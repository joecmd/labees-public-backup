class ReturnsApi {
  static const String issues = '/admin/orders/issues';
  static const String issueDetail = '/orders/{orderId}/issues/{issueId}';
  static const String updateIssueStatus =
      '/orders/{orderId}/issues/{issueId}/status';

  // Vendor-scoped endpoints
  static const String vendorBrandIssues = '/brands/{brandId}/issues';
}
