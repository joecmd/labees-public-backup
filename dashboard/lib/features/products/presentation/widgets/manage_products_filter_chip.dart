import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/widgets/app_dropdown_field.dart';

class ManageProductsFilterChip extends StatelessWidget {
  final String label;
  final String? value;
  final ValueChanged<String?> onChanged;
  final List<DropdownMenuItem<String>> items;

  const ManageProductsFilterChip({
    super.key,
    required this.label,
    required this.onChanged,
    this.value,
    this.items = const [],
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180.w,
      child: AppDropdownField<String>(
        hintText: label,
        value: value,
        isClearable: true,
        onChanged: onChanged,
        items: items,
      ),
    );
  }
}
