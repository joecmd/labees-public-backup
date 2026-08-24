import 'package:json_annotation/json_annotation.dart';
import 'package:labees_dashboard/features/orders/data/models/order_json_helpers.dart';

part 'order_customer_model.g.dart';

@JsonSerializable()
class OrderCustomerModel {
  final String id;
  final String fullName;
  final String email;
  final String? phone;

  const OrderCustomerModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
  });

  factory OrderCustomerModel.fromJson(Map<String, dynamic> json) =>
      OrderCustomerModel(
        id: orderString(json['id'] ?? json['_id']),
        fullName: orderString(
          json['fullName'] ?? json['name'],
          fallback: 'Customer',
        ),
        email: orderString(json['email']),
        phone: nullableOrderString(json['phone'] ?? json['phoneNumber']),
      );

  Map<String, dynamic> toJson() => _$OrderCustomerModelToJson(this);
}
