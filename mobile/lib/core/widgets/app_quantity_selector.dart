import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';

class AppQuantitySelector extends StatefulWidget {
  const AppQuantitySelector({
    super.key,
    required this.availableQuantity,
    this.initialQuantity = 1,
    this.onQuantityChanged,
  });
  final int availableQuantity;
  final int initialQuantity;
  final Function(int)? onQuantityChanged;

  @override
  State<AppQuantitySelector> createState() => _AppQuantitySelectorState();
}

class _AppQuantitySelectorState extends State<AppQuantitySelector> {
  late int quantity;

  @override
  void initState() {
    super.initState();
    quantity = widget.initialQuantity;
  }

  @override
  void didUpdateWidget(covariant AppQuantitySelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuantity != widget.initialQuantity &&
        quantity != widget.initialQuantity) {
      quantity = widget.initialQuantity;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border.all(color: AppColors.mainDarkBlueColor, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(color: AppColors.mainDarkBlueColor),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                ),
                onTap: () {
                  setState(() {
                    if (quantity > 1) quantity--;
                    if (widget.onQuantityChanged != null) {
                      widget.onQuantityChanged!(quantity);
                    }
                  });
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  child: Icon(
                    Icons.remove_rounded,
                    color: AppColors.whiteColor,
                    size: 26.sp,
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 52.w,
            decoration: BoxDecoration(color: AppColors.whiteColor),
            child: Center(
              child: Text("$quantity", style: TextStyles.cairo20BlackSemiBold),
            ),
          ),
          Container(
            decoration: BoxDecoration(color: AppColors.mainDarkBlueColor),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
                onTap: () {
                  setState(() {
                    if (quantity < widget.availableQuantity) quantity++;
                    if (widget.onQuantityChanged != null) {
                      widget.onQuantityChanged!(quantity);
                    }
                  });
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  child: Icon(
                    Icons.add_rounded,
                    color: AppColors.whiteColor,
                    size: 26.sp,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
