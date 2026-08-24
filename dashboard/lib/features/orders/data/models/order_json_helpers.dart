import 'package:labees_dashboard/core/helpers/constants.dart';

/// Defensive readers for order payloads. Orders created by older releases do
/// not always contain every field that newer dashboard models expect, and some
/// numeric values were stored as strings. Keeping the compatibility logic in
/// one place prevents a single legacy order from becoming `defaultError`.
String orderString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  if (value is String) return value;
  if (value is num || value is bool) return value.toString();
  if (value is Map) {
    for (final key in const [
      'name',
      'fullName',
      'title',
      'label',
      'value',
      'en',
      'id',
    ]) {
      if (value.containsKey(key)) {
        final nested = orderString(value[key]);
        if (nested.isNotEmpty) return nested;
      }
    }
  }
  return fallback;
}

String? nullableOrderString(dynamic value) {
  final result = orderString(value).trim();
  return result.isEmpty ? null : result;
}

double orderDouble(dynamic value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  return double.tryParse(orderString(value)) ?? fallback;
}

int orderInt(dynamic value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  return int.tryParse(orderString(value)) ?? fallback;
}

DateTime orderDate(dynamic value) {
  if (value is DateTime) return value;
  if (value is num) {
    return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true);
  }
  return DateTime.tryParse(orderString(value)) ??
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}

Map<String, dynamic> orderMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

List<Map<String, dynamic>> orderMapList(dynamic value) {
  if (value is! List) return const [];
  return value.map(orderMap).where((item) => item.isNotEmpty).toList();
}

OrderStatus orderStatus(dynamic value) {
  if (value is OrderStatus) return value;
  final normalized = orderString(value).trim().toLowerCase().replaceAll('-', '_').replaceAll(' ', '_');
  return switch (normalized) {
    'pending' => OrderStatus.pending,
    'preparing' || 'processing' || 'accepted' => OrderStatus.preparing,
    'cancellation_requested' || 'cancel_request' =>
      OrderStatus.cancellationRequested,
    'out_for_delivery' || 'outfordelivery' || 'shipped' =>
      OrderStatus.outForDelivery,
    'delivered' || 'complete' || 'completed' => OrderStatus.delivered,
    'cancelled' || 'canceled' || 'rejected' => OrderStatus.cancelled,
    _ => OrderStatus.pending,
  };
}
