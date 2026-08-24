import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_table.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';

Widget buildSectionTitle(String title) {
  return Padding(
    padding: EdgeInsets.only(bottom: 16.h, top: 24.h),
    child: Text(
      title,
      style: TextStyle(
        fontFamily: FontFamilyHelper.cairo,
        fontSize: 18.sp,
        fontWeight: FontWeightHelper.bold,
        color: AppColors.mainDarkBlueColor,
      ),
    ),
  );
}

class InfoRowContainer extends StatelessWidget {
  final Widget child;
  const InfoRowContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 20.h),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFEFEFEF), width: 1)),
      ),
      child: child,
    );
  }
}

class InfoCell extends StatelessWidget {
  final String label;
  final String value;
  const InfoCell({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 14.sp,
            fontWeight: FontWeightHelper.regular,
            color: AppColors.greyBlueColor,
          ),
        ),
        Gap(4.h),
        Text(
          value,
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 14.sp,
            fontWeight: FontWeightHelper.regular,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
      ],
    );
  }
}

typedef _OrderItemData = ({
  Color thumbnailColor,
  String sku,
  String color,
  String size,
  String quantity,
  String price,
  String total,
});

const List<_OrderItemData> _kMockOrderItems = [
  (
    thumbnailColor: Color(0xFFF1E6DA),
    sku: 'SKU12345',
    color: 'Blue',
    size: 'M',
    quantity: '1',
    price: 'QAR 25.00',
    total: 'QAR 25.00',
  ),
  (
    thumbnailColor: Color(0xFF334A6A),
    sku: 'SKU67890',
    color: 'Black',
    size: '32',
    quantity: '1',
    price: 'QAR 75.00',
    total: 'QAR 75.00',
  ),
];

class OrderItemsTable extends StatelessWidget {
  const OrderItemsTable({super.key});

  static TextStyle get _cellStyle => TextStyle(
    fontFamily: FontFamilyHelper.cairo,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.regular,
    color: AppColors.greyBlueColor,
  );

  static Widget _textCell(String text) => Padding(
    padding: EdgeInsets.symmetric(vertical: 24.h),
    child: Text(text, style: _cellStyle),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTable<_OrderItemData>(
          items: _kMockOrderItems,
          shrinkWrap: true,
          showOuterBorder: false,
          headerBackgroundColor: AppColors.whiteColor,
          rowColor: AppColors.whiteColor,
          rowHeight: null, // auto-size to tallest cell
          rowDividerColor: const Color(0xFFEFEFEF),
          columns: [
            AppTableColumn(
              label: 'Product',
              flex: 2,
              cellBuilder: (item) => Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: item.thumbnailColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
            AppTableColumn(
              label: 'SKU',
              flex: 3,
              cellBuilder: (item) => _textCell(item.sku),
            ),
            AppTableColumn(
              label: 'Color',
              flex: 2,
              cellBuilder: (item) => _textCell(item.color),
            ),
            AppTableColumn(
              label: 'Size',
              flex: 2,
              cellBuilder: (item) => _textCell(item.size),
            ),
            AppTableColumn(
              label: 'Quantity',
              flex: 2,
              cellBuilder: (item) => _textCell(item.quantity),
            ),
            AppTableColumn(
              label: 'Price',
              flex: 2,
              cellBuilder: (item) => _textCell(item.price),
            ),
            AppTableColumn(
              label: 'Total',
              flex: 2,
              cellBuilder: (item) => _textCell(item.total),
            ),
          ],
        ),
        Gap(24.h),
        // Subtotals block
        InfoRowContainer(
          child: Row(
            children: [
              Expanded(
                child: const InfoCell(label: 'Subtotal', value: 'QAR 100.00'),
              ),
              Expanded(
                child: const InfoCell(label: 'Shipping Fee', value: 'QAR 5.00'),
              ),
            ],
          ),
        ),
        InfoRowContainer(
          child: Row(
            children: [
              Expanded(
                child: const InfoCell(label: 'Total Amount', value: 'QAR 105.00'),
              ),
              Expanded(child: const SizedBox()),
            ],
          ),
        ),
      ],
    );
  }
}

class OrderDetailsActionRow extends StatelessWidget {
  const OrderDetailsActionRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppTextButton(
          text: 'orders.update_order_status'.tr(),
          onPressed: () {},
          borderRadius: 8.r,
          buttonMinSize: Size(0, 0),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          textStyle: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 14.sp,
            fontWeight: FontWeightHelper.bold,
            color: Colors.white,
          ),
        ),
        Gap(12.w),
        AppTextButton(
          // FR-010: "Reject Order" → "Cancel Order".
          text: 'orders.cancel_order'.tr(),
          onPressed: () {},
          backgroundColor: const Color(0xFFEFEFEF),
          borderRadius: 8.r,
          buttonMinSize: Size(0, 0),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          textStyle: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 14.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
      ],
    );
  }
}
