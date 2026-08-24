import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/cart/data/models/cart_brand_group_model.dart';
import 'package:labees/features/cart/presentation/widgets/cart_item_widget.dart';

class BrandCartSection extends StatelessWidget {
  const BrandCartSection({
    super.key,
    required this.brandGroup,
    required this.onCheckout,
  });

  final CartBrandGroupModel brandGroup;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final brandName =
        brandGroup.brand?.name ?? context.tr(LocaleKeys.common_unknownBrand);
    final items = brandGroup.items ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Brand Header
        Text(
          '${context.tr(LocaleKeys.cart_from)} $brandName',
          style: TextStyles.cairo18DarkBlueBold,
        ),
        Gap(16.h),
        // Cart Items
        ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return CartItemWidget(item: item);
          },
          separatorBuilder: (context, index) => Gap(16.h),
        ),
        Gap(20.h),
        // Checkout Button
        Align(
          alignment: Alignment.center,
          child: AppTextButton(
            onPressed: onCheckout,
            text: '${context.tr(LocaleKeys.cart_checkoutFrom)} $brandName',
            textStyle: TextStyles.cairo16WhiteBold,
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
            buttonMinSize: Size(0, 0),
            borderRadius: 200,
          ),
        ),
      ],
    );
  }
}
