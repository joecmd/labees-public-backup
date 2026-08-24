import 'package:flutter/material.dart';
import 'package:labees_dashboard/core/widgets/app_dropdown_field.dart';

class OrdersFilterChip extends StatelessWidget {
  final String hintText;
  final String? value;
  final List<DropdownMenuItem<String>> items;
  final void Function(String?) onChanged;

  const OrdersFilterChip({
    super.key,
    required this.hintText,
    required this.items,
    required this.onChanged,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    return AppDropdownField<String>(
      hintText: hintText,
      value: value,
      isClearable: true,
      items: items,
      onChanged: onChanged,
    );
  }
}
