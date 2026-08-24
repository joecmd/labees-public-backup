import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/field_validators.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/gender_toggle.dart';
import 'package:labees_dashboard/features/users/data/models/brand_owner_detail_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_revenue_chart_model.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/vendor_info_field.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/vendor_revenue_chart.dart';

/// Left panel: Vendor Information + Banking & Payment cards stacked vertically.
class VendorDetailInfoPanel extends StatelessWidget {
  final bool isEditing;
  final BrandOwnerDetailModel? profile;
  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController phoneCtrl;

  /// FR-017: in edit mode the brand name is hidden and this gender dropdown is
  /// shown in its place.
  final Gender? selectedGender;
  final ValueChanged<Gender?>? onGenderSelected;
  // TODO(#006): Banking/address fields (addressCtrl, bankNameCtrl, ibanCtrl) are
  // commented out — their cards/fields are disabled pending API support.
  // final TextEditingController addressCtrl;
  // final TextEditingController bankNameCtrl;
  // final TextEditingController ibanCtrl;

  const VendorDetailInfoPanel({
    super.key,
    required this.isEditing,
    this.profile,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.phoneCtrl,
    this.selectedGender,
    this.onGenderSelected,
    // TODO(#006): re-add when banking/address API exists.
    // required this.addressCtrl,
    // required this.bankNameCtrl,
    // required this.ibanCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppColors.mainDarkBlueColor.withValues(alpha: 0.2),
            blurRadius: 20.r,
            offset: Offset(0, 10.h),
          ),
        ],
      ),
      child: Column(
        children: [
          _infoCard(context),
          // TODO(#issue): Banking fields (bankName, IBAN, payoutStatus) absent from
          // GET /admin/brand-owners/:id response — re-enable when API exposes them.
          // SizedBox(height: 16.h),
          // _bankingCard(context),
        ],
      ),
    );
  }

  Widget _infoCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.offWhiteColor),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(isEditing ? 'VENDOR INFORMATION' : 'Vendor Information'),
          Divider(height: 1, color: AppColors.offWhiteColor),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VendorInfoField(
                  label: 'Full Name',
                  value: profile?.fullName ?? '-',
                  isEditing: isEditing,
                  controller: nameCtrl,
                  validator: (v) => AddUserFieldValidators.name(v, 'Full name'),
                ),
                VendorInfoField(
                  label: 'Email Address',
                  value: profile?.email ?? '-',
                  isEditing: isEditing,
                  controller: emailCtrl,
                  validator: AddUserFieldValidators.email,
                ),
                VendorInfoField(
                  label: 'Phone Number',
                  value: profile?.phoneNumber ?? '-',
                  isEditing: isEditing,
                  controller: phoneCtrl,
                  validator: AddUserFieldValidators.phone,
                ),
                // FR-017: view mode shows the brand name; edit mode replaces it
                // with the gender dropdown (vendor-form style, no overflow).
                if (isEditing)
                  Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gender',
                          style: TextStyle(
                            fontFamily: FontFamilyHelper.cairo,
                            fontSize: 13.sp,
                            fontWeight: FontWeightHelper.medium,
                            color: AppColors.greyBlueColor,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        GenderDropdownField(
                          selected: selectedGender,
                          onSelected: onGenderSelected ?? (_) {},
                        ),
                      ],
                    ),
                  )
                else
                  // FR-017: view mode mirrors edit mode — show Gender here (the
                  // brand/store name is shown in the screen header instead).
                  VendorInfoField(
                    label: 'Gender',
                    value: switch (profile?.gender) {
                      Gender.male => 'Male',
                      Gender.female => 'Female',
                      null => '-',
                    },
                  ),
                // TODO(#issue): Address has no equivalent field in GET /admin/brand-owners/:id response (U2)
                // VendorInfoField(
                //   label: 'Address',
                //   value: '-',
                //   isEditing: isEditing,
                //   controller: addressCtrl,
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget _bankingCard(BuildContext context) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       border: Border.all(color: AppColors.offWhiteColor),
  //       borderRadius: BorderRadius.circular(20.r),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         _cardHeader(isEditing ? 'BANKING & PAYMENT' : 'Banking & Payment'),
  //         Divider(height: 1, color: AppColors.offWhiteColor),
  //         Padding(
  //           padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               VendorInfoField(label: 'Bank Name', value: '-', isEditing: isEditing, controller: bankNameCtrl),
  //               VendorInfoField(label: 'IBAN / Account Number', value: '-', isEditing: isEditing, controller: ibanCtrl),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _cardHeader(String title) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(19.r),
          topRight: Radius.circular(19.r),
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: isEditing ? 13.sp : 16.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
          letterSpacing: isEditing ? 0.8 : 0,
        ),
      ),
    );
  }
}

/// Right panel: Vendor Performance chart card.
class VendorPerformanceCard extends StatelessWidget {
  final VendorRevenueChartModel chart;

  const VendorPerformanceCard({super.key, required this.chart});

  @override
  Widget build(BuildContext context) {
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
                Text(
                  'Vendor Performance',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                // TODO(#006): "Last 30 Days" period filter commented out —
                // no API-backed period switching; re-enable when supported.
                // const Spacer(),
                // AppDropdownField<String>(
                //   value: 'Last 30 Days',
                //   hintText: 'Select Period',
                //   backgroundColor: Colors.white,
                //   borderRadius: 8.r,
                //   textStyle: TextStyle(...),
                //   items: ['Last 30 Days', 'Last 7 Days', 'Last Year']...,
                //   onChanged: (_) {},
                // ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.offWhiteColor),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Revenue Trend',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Monthly revenue analytics for StyleHub.',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 13.sp,
                    fontWeight: FontWeightHelper.medium,
                    color: AppColors.greyBlueColor,
                  ),
                ),
                SizedBox(height: 16.h),
                AspectRatio(
                  aspectRatio: 10 / 7,
                  child: Container(
                    // height: 600.h,
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    padding: EdgeInsets.all(12.w),
                    child: VendorRevenueChart(chart: chart),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
