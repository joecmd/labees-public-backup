import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/widgets/app_dropdown_field.dart';

/// Dashboard month selector. Offers the current month plus the previous 11
/// (Shopify-style), as `YYYY-MM` values with friendly labels ("July 2026").
/// Emits the selected `YYYY-MM`; the caller refetches the stat cards for it.
class MonthPicker extends StatelessWidget {
  const MonthPicker({
    super.key,
    required this.selectedMonth,
    required this.onChanged,
    this.now,
  });

  /// Selected value as `YYYY-MM`, or null for the default (current month).
  final String? selectedMonth;
  final ValueChanged<String?> onChanged;

  /// Injectable for tests; defaults to DateTime.now().
  final DateTime? now;

  static const List<String> _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  String _key(int year, int month) =>
      '$year-${month.toString().padLeft(2, '0')}';

  String _label(int year, int month) => '${_monthNames[month - 1]} $year';

  @override
  Widget build(BuildContext context) {
    final base = now ?? DateTime.now();
    // Build the last 12 months, most recent first.
    final options = <({String value, String label})>[];
    for (var i = 0; i < 12; i++) {
      final d = DateTime(base.year, base.month - i, 1);
      options.add((value: _key(d.year, d.month), label: _label(d.year, d.month)));
    }
    // Default selection = current month if none picked.
    final current = _key(base.year, base.month);
    final value = selectedMonth ?? current;

    return SizedBox(
      width: 180.w,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.offWhiteColor, width: 2),
          borderRadius: BorderRadius.circular(11.r),
        ),
        child: AppDropdownField<String>(
          hintText: 'Select month',
          backgroundColor: AppColors.whiteColor,
          value: value,
          items: options
              .map(
                (o) => DropdownMenuItem(value: o.value, child: Text(o.label)),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
