import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/catalog_asset_helper.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_section_with_header.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/features/cart/data/models/cart_brand_group_model.dart';
import 'package:labees/features/checkout/data/models/checkout_quote_model.dart';
import 'package:labees/features/checkout/presentation/cubits/checkout_cubit.dart';
import 'package:labees/features/checkout/presentation/cubits/checkout_state.dart';

class OrderSummarySection extends StatefulWidget {
  const OrderSummarySection({super.key, required this.brandGroup});

  final CartBrandGroupModel brandGroup;

  @override
  State<OrderSummarySection> createState() => _OrderSummarySectionState();
}

class _OrderSummarySectionState extends State<OrderSummarySection> {
  final _couponController = TextEditingController();
  CheckoutQuoteModel? _quote;
  String? _couponError;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.brandGroup.items ?? [];
    return BlocListener<CheckoutCubit, CheckoutState>(
      listenWhen: (_, current) =>
          current is QuoteSuccess || current is QuoteError,
      listener: (context, state) {
        state.whenOrNull(
          quoteSuccess: (quote) => setState(() {
            _quote = quote;
            _couponError = null;
          }),
          quoteError: (message) => setState(() {
            _quote = null;
            _couponError = message;
          }),
        );
      },
      child: AppSectionWithHeader(
        sectionName: context.tr(LocaleKeys.checkout_orderSummary),
        children: [
          ListView.separated(
            separatorBuilder: (_, _) => Gap(12.h),
            itemBuilder: (_, index) {
              final item = items[index];
              final product = item.product;
              final imagePath = product?.imagePath ?? '';
              return _ProductItem(
                imagePath: imagePath,
                name:
                    product?.name ??
                    context.tr(LocaleKeys.common_unknownProduct),
                price: (item.unitPrice ?? item.priceAtAdd ?? 0).toStringAsFixed(
                  2,
                ),
                quantity: item.quantity ?? 0,
              );
            },
            itemCount: items.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
          ),
          Gap(12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextFormField(
                  hintText: context.tr(LocaleKeys.checkout_couponCode),
                  controller: _couponController,
                  validator: (_) => null,
                  onChanged: (_) {
                    if (_couponError != null) {
                      setState(() => _couponError = null);
                    }
                  },
                ),
              ),
              Gap(8.w),
              BlocBuilder<CheckoutCubit, CheckoutState>(
                buildWhen: (_, current) =>
                    current is QuoteLoading ||
                    current is QuoteSuccess ||
                    current is QuoteError,
                builder: (context, state) => AppTextButton(
                  text: context.tr(LocaleKeys.checkout_applyCode),
                  buttonMinSize: Size(88.w, 48.h),
                  onPressed: state is QuoteLoading ? null : _applyCoupon,
                  textStyle: TextStyles.cairo14WhiteBold,
                  child: state is QuoteLoading
                      ? SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),
          if (_couponError != null) ...[
            Gap(4.h),
            Text(_couponError!, style: TextStyles.cairo14RedBold),
          ],
          if (_quote?.freeShipping == true) ...[
            Gap(4.h),
            Text(
              context.tr(LocaleKeys.checkout_freeShippingApplied),
              style: TextStyles.cairo14BlackRegular.copyWith(
                color: AppColors.tealColor,
              ),
            ),
          ],
          Gap(8.h),
          _TextAndPrice(
            text: context.tr(LocaleKeys.checkout_subtotal),
            price: (_quote?.subtotal ?? widget.brandGroup.subtotal ?? 0)
                .toStringAsFixed(2),
          ),
          Gap(8.h),
          _TextAndPrice(
            text: context.tr(LocaleKeys.checkout_delivery),
            price: (_quote?.shippingCost ?? widget.brandGroup.shippingCost ?? 0)
                .toStringAsFixed(2),
          ),
          if ((_quote?.discount ?? 0) > 0) ...[
            Gap(8.h),
            _TextAndPrice(
              text: context.tr(LocaleKeys.checkout_discount),
              price: '-${_quote!.discount.toStringAsFixed(2)}',
            ),
          ],
          Gap(8.h),
          _TextAndPrice(
            text: context.tr(LocaleKeys.checkout_total),
            price: (_quote?.total ?? widget.brandGroup.total ?? 0)
                .toStringAsFixed(2),
          ),
        ],
      ),
    );
  }

  void _applyCoupon() {
    final brandId = widget.brandGroup.brand?.id;
    if (brandId == null) return;
    final code = _couponController.text.trim();
    context.read<CheckoutCubit>().fetchQuote(
      brandId,
      couponCode: code.isEmpty ? null : code,
    );
  }
}

class _TextAndPrice extends StatelessWidget {
  const _TextAndPrice({required this.text, required this.price});
  final String text;
  final String price;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 16.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(text, style: TextStyles.cairo16BlackMedium),
        Text(
          '${context.tr(LocaleKeys.product_qat)} $price',
          style: TextStyles.cairo16BlackMedium,
        ),
      ],
    ),
  );
}

class _ProductItem extends StatelessWidget {
  const _ProductItem({
    required this.imagePath,
    required this.name,
    required this.price,
    required this.quantity,
  });
  final String imagePath;
  final String name;
  final String price;
  final int quantity;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 56.w,
        height: 56.w,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          color: AppColors.offWhiteColor,
        ),
        child: CatalogAssetImage(
          imageUrl: imagePath,
          fallbackAsset: CatalogAssets.productImages(name).first,
          fit: BoxFit.cover,
        ),
      ),
      Gap(16.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: TextStyles.cairo16BlackBold,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${context.tr(LocaleKeys.common_qty)} $quantity',
              style: TextStyles.cairo16GreyBlueRegular,
            ),
          ],
        ),
      ),
      Gap(16.w),
      Text(
        '${context.tr(LocaleKeys.product_qat)} $price',
        style: TextStyles.cairo16BlackMedium,
      ),
    ],
  );
}
