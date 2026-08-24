import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/product/presentation/cubits/product_cubit.dart';
import 'package:labees/features/product/presentation/cubits/product_state.dart';
import 'package:labees/features/reviews/data/models/review_model.dart';
import 'package:labees/features/reviews/data/models/submit_review_request_model.dart';
import 'package:labees/features/reviews/data/models/update_review_request_model.dart';

class AddReviewBottomSheet extends StatefulWidget {
  const AddReviewBottomSheet({
    super.key,
    this.productId,
    this.existingReview,
  });

  final String? productId;
  final ReviewModel? existingReview;

  @override
  State<AddReviewBottomSheet> createState() => _AddReviewBottomSheetState();
}

class _AddReviewBottomSheetState extends State<AddReviewBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _bodyController;
  late int _selectedRating;
  var _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedRating = widget.existingReview?.rating ?? 1;
    _titleController = TextEditingController(
      text: widget.existingReview?.title ?? '',
    );
    _bodyController = TextEditingController(
      text: widget.existingReview?.comment ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _submitReview() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      final cubit = context.read<ProductCubit>();
      final productId = widget.productId ?? cubit.currentProduct?.id;

      if (productId == null) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr(LocaleKeys.reviews_product_not_loaded))),
        );
        return;
      }

      if (widget.existingReview != null) {
        // Update existing review
        cubit.updateReview(
          productId,
          widget.existingReview!.id,
          UpdateReviewRequestModel(
            rating: _selectedRating,
            title: _titleController.text,
            comment: _bodyController.text,
          ),
        );
      } else {
        // Submit new review
        cubit.submitReview(
          productId,
          SubmitReviewRequestModel(
            rating: _selectedRating,
            title: _titleController.text,
            comment: _bodyController.text,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingReview != null;

    return BlocListener<ProductCubit, ProductState>(
      listener: (context, state) {
        final stateString = state.toString();
        if (stateString.contains('ProductSubmitSuccess')) {
          setState(() => _isLoading = false);
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr(LocaleKeys.reviews_added_success))),
          );
        } else if (stateString.contains('ProductSubmitError')) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(stateString.split("'")[1]),
              backgroundColor: Colors.red,
            ),
          );
        } else if (stateString.contains('ProductUpdateSuccess')) {
          setState(() => _isLoading = false);
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr(LocaleKeys.reviews_updated_success))),
          );
        } else if (stateString.contains('ProductUpdateError')) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(stateString.split("'")[1]),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24.w,
          right: 24.w,
          top: 24.h,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: DefaultTextStyle(
              style: TextStyles.cairo15BlackBold,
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
                          borderRadius: BorderRadius.circular(2.w),
                        ),
                      ),
                    ),
                    Gap(24.h),
                    Text(
                      isEditing ? context.tr(LocaleKeys.reviews_edit_review) : context.tr(LocaleKeys.reviews_add_review),
                      style: TextStyles.cairo20BlackBold,
                    ),
                    Gap(24.h),
                    Text(context.tr(LocaleKeys.reviews_rating), style: TextStyles.cairo15BlackBold),
                    Gap(8.h),
                    Row(
                      children: List.generate(
                        5,
                        (index) => GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedRating = index + 1;
                            });
                          },
                          child: Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: Icon(
                              Icons.star,
                              size: 32.sp,
                              color: index < _selectedRating
                                  ? const Color(0xFFFFC107)
                                  : AppColors.greyColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Gap(16.h),
                    Text(context.tr(LocaleKeys.reviews_review_title_label), style: TextStyles.cairo15BlackBold),
                    Gap(8.h),
                    AppTextFormField(
                      controller: _titleController,
                      hintText: context.tr(LocaleKeys.reviews_review_title_hint),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return context.tr(LocaleKeys.reviews_title_required);
                        }
                        return null;
                      },
                    ),
                    Gap(16.h),
                    Text(context.tr(LocaleKeys.reviews_review_body_label), style: TextStyles.cairo15BlackBold),
                    Gap(8.h),
                    AppTextFormField(
                      controller: _bodyController,
                      hintText: context.tr(LocaleKeys.reviews_review_body_hint),
                      maxLines: 4,
                      minLines: 4,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return context.tr(LocaleKeys.reviews_body_required);
                        }
                        return null;
                      },
                    ),
                    Gap(24.h),
                    AppTextButton(
                      onPressed: _isLoading ? null : _submitReview,
                      text: isEditing ? context.tr(LocaleKeys.reviews_update_review) : context.tr(LocaleKeys.reviews_submit),
                      child: _isLoading
                          ? SizedBox(
                              width: 16.sp,
                              height: 16.sp,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : null,
                    ),
                    Gap(16.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
