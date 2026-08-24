abstract class CustomerDetailApi {
  static const String customers = '/admin/customers';
  static const String customerDetail = '/admin/customers/{customerId}';
  static const String customerStats = '/admin/customers/{customerId}/stats';
  static const String customerOrders = '/admin/customers/{customerId}/orders';
  static const String customerActivity =
      '/admin/customers/{customerId}/activity';
  static const String updateCustomer = '/admin/customers/{customerId}';
  static const String deleteCustomer = '/admin/customers/{customerId}';
}
