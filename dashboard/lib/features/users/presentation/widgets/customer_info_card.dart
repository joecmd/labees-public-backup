import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/field_validators.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/gender_toggle.dart';
import 'package:labees_dashboard/features/users/data/models/customer_detail_model.dart';

/// Customer information card with avatar + labelled info grid.
class CustomerInfoCard extends StatelessWidget {
  final CustomerDetailModel? profile;
  final bool isEditing;
  final TextEditingController? nameCtrl;
  final TextEditingController? emailCtrl;
  final TextEditingController? phoneCtrl;
  final Gender? selectedGender;
  final ValueChanged<Gender?>? onGenderSelected;

  const CustomerInfoCard({
    super.key,
    this.profile,
    this.isEditing = false,
    this.nameCtrl,
    this.emailCtrl,
    this.phoneCtrl,
    this.selectedGender,
    this.onGenderSelected,
  });

  @override
  Widget build(BuildContext context) {
    final avatarUrl = profile?.avatarUrl;
    final initials = _initials(profile?.fullName);
    final genderLabel = profile?.gender?.name ?? '—';
    final dobLabel = profile?.dob != null
        ? DateFormat('MMM d, y').format(profile!.dob!)
        : '—';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.offWhiteColor),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.mainDarkBlueColor.withValues(alpha: 0.2),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(19.r),
                topRight: Radius.circular(19.r),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: 18.sp,
                  color: AppColors.mainDarkBlueColor,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Customer Information',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.offWhiteColor),

          Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Container(
                  width: 85.w,
                  height: 85.h,
                  decoration: const BoxDecoration(
                    color: AppColors.mainDarkBlueColor,
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: avatarUrl != null && avatarUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: avatarUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, _) => const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          errorWidget: (_, _, _) => Center(
                            child: Text(
                              initials,
                              style: TextStyle(
                                fontFamily: FontFamilyHelper.cairo,
                                fontSize: 26.sp,
                                fontWeight: FontWeightHelper.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            initials,
                            style: TextStyle(
                              fontFamily: FontFamilyHelper.cairo,
                              fontSize: 26.sp,
                              fontWeight: FontWeightHelper.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                ),
                SizedBox(width: 20.w),

                Expanded(
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomerInfoColumn(
                            label: 'Full Name',
                            value: profile?.fullName ?? '—',
                            isEditing: isEditing,
                            controller: nameCtrl,
                            validator: (v) =>
                                AddUserFieldValidators.name(v, 'Full name'),
                          ),
                          SizedBox(width: 24.w),
                          CustomerInfoColumn(
                            label: 'Email Address',
                            value: profile?.email ?? '—',
                            isEditing: isEditing,
                            controller: emailCtrl,
                            validator: AddUserFieldValidators.email,
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomerInfoColumn(
                            label: 'Phone Number',
                            value: profile?.phoneNumber ?? '—',
                            isEditing: isEditing,
                            controller: phoneCtrl,
                            validator: AddUserFieldValidators.phone,
                          ),
                          SizedBox(width: 24.w),
                          CustomerInfoColumn(
                            label: 'Date of Birth',
                            value: dobLabel,
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Gender',
                                  style: TextStyle(
                                    fontFamily: FontFamilyHelper.cairo,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeightHelper.medium,
                                    color: AppColors.greyBlueColor,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                if (isEditing && onGenderSelected != null)
                                  // FR-006: width-flexible dropdown (no overflow
                                  // in the narrow info column).
                                  GenderDropdownField(
                                    selected: selectedGender,
                                    onSelected: onGenderSelected!,
                                  )
                                else
                                  Text(
                                    genderLabel,
                                    style: TextStyle(
                                      fontFamily: FontFamilyHelper.cairo,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeightHelper.medium,
                                      color: AppColors.mainDarkBlueColor,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(width: 24.w),
                          CustomerInfoColumn(
                            label: 'Member Since',
                            value: profile != null
                                ? DateFormat(
                                    'MMM d, y',
                                  ).format(profile!.createdAt)
                                : '—',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}

/// Labelled info column used inside [CustomerInfoCard].
class CustomerInfoColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool isEditing;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  const CustomerInfoColumn({
    super.key,
    required this.label,
    required this.value,
    this.isEditing = false,
    this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 12.sp,
              fontWeight: FontWeightHelper.medium,
              color: AppColors.greyBlueColor,
            ),
          ),
          SizedBox(height: 4.h),
          if (isEditing && controller != null)
            AppTextFormField(
              hintText: '',
              fillColor: Colors.white,
              controller: controller,
              validator: validator ?? (_) => null,
              inputStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 14.sp,
                color: AppColors.mainDarkBlueColor,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: BorderSide(
                  color: AppColors.greyBlueColor.withValues(alpha: 0.4),
                  width: 0.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: BorderSide(
                  color: AppColors.greyBlueColor.withValues(alpha: 0.4),
                  width: 0.5,
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 10.w,
                vertical: 8.h,
              ),
            )
          else
            Text(
              value,
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 14.sp,
                fontWeight: FontWeightHelper.medium,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
        ],
      ),
    );
  }
}
