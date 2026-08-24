import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/features/cart/data/models/cart_measurements_model.dart';
import 'package:labees/features/product/domain/entities/product_entity.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';

class MeasurementsBottomSheet extends StatefulWidget {
  const MeasurementsBottomSheet({
    super.key,
    required this.product,
    required this.quantity,
  });

  final ProductEntity product;
  final int quantity;

  @override
  State<MeasurementsBottomSheet> createState() =>
      _MeasurementsBottomSheetState();
}

class _MeasurementsBottomSheetState extends State<MeasurementsBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  late final Map<String, TextEditingController> _fieldControllers;

  @override
  void initState() {
    super.initState();
    _fieldControllers = {
      for (final field in widget.product.measurementFields)
        field: TextEditingController(),
    };
  }

  @override
  void dispose() {
    for (final controller in _fieldControllers.values) {
      controller.dispose();
    }
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final notes = _notesController.text.trim();
    final measurements = CartMeasurementsModel(
      values: {
        for (final entry in _fieldControllers.entries)
          entry.key: entry.value.text.trim(),
      },
      notes: notes.isEmpty ? null : notes,
    );

    context.read<ProductCubit>().addToCart(
      widget.quantity,
      measurements: measurements,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24.w,
        right: 24.w,
        top: 16.h,
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.greyColor,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                Gap(20.h),
                Text(
                  LocaleKeys.measurements_title.tr(),
                  style: TextStyles.cairo20BlackBold,
                ),
                Gap(20.h),
                ..._fieldControllers.entries.expand(
                  (entry) => [
                    Text(entry.key, style: TextStyles.cairo15BlackBold),
                    Gap(8.h),
                    AppTextFormField(
                      controller: entry.value,
                      hintText: LocaleKeys.measurements_cm_hint.tr(),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) => value?.trim().isEmpty ?? true
                          ? LocaleKeys.measurements_required.tr()
                          : null,
                    ),
                    Gap(16.h),
                  ],
                ),
                Text(
                  LocaleKeys.measurements_notes.tr(),
                  style: TextStyles.cairo15BlackBold,
                ),
                Gap(8.h),
                AppTextFormField(
                  controller: _notesController,
                  hintText: LocaleKeys.measurements_notes_hint.tr(),
                  minLines: 3,
                  maxLines: 3,
                  validator: (_) => null,
                ),
                Gap(24.h),
                AppTextButton(
                  onPressed: _submit,
                  text: LocaleKeys.product_addToCart.tr(),
                ),
                Gap(16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
