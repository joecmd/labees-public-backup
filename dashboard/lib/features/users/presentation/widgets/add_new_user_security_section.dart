import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_form_widgets.dart';

/// Account Security section + form action buttons for Add New User.
///
/// Shared by both the Vendor form (section 05) and the Customer/Admin form
/// (section 02). Pass [sectionNumber], [submitLabel], and [showInviteEmail]
/// to customise per user type.
class AddNewUserSecuritySection extends StatefulWidget {
  final TextEditingController passwordController;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final String sectionNumber;
  final String submitLabel;
  final bool showInviteEmail;
  final bool isLoading;
  final String? Function(String?)? passwordValidator;

  const AddNewUserSecuritySection({
    super.key,
    required this.passwordController,
    required this.onCancel,
    required this.onSubmit,
    this.sectionNumber = '05',
    this.submitLabel = 'Create Vendor User',
    this.showInviteEmail = false,
    this.isLoading = false,
    this.passwordValidator,
  });

  @override
  State<AddNewUserSecuritySection> createState() =>
      _AddNewUserSecuritySectionState();
}

class _AddNewUserSecuritySectionState extends State<AddNewUserSecuritySection> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AddNewUserSectionTitle(
          number: widget.sectionNumber,
          title: 'Account Security',
        ),
        SizedBox(height: 16.h),
        Text(
          'Temporary Password',
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 15.sp,
            fontWeight: FontWeightHelper.medium,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.offWhiteColor, width: 1.5),
          ),
          child: AppTextFormField(
            hintText: 'Enter temporary password',
            preffixIcon: Icons.lock_outline,
            fillColor: AppColors.whiteColor,
            controller: widget.passwordController,
            borderRadius: 8.r,
            validator: widget.passwordValidator ?? (_) => null,
            isObscure: _obscurePassword,
            suffixWidget: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 18.sp,
                color: AppColors.greyBlueColor,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 4.w,
              vertical: 12.h,
            ),
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          'User will be prompted to change this upon first login.',
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 13.sp,
            fontWeight: FontWeightHelper.medium,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        // if (widget.showInviteEmail) ...[
        //   SizedBox(height: 18.h),
        //   GestureDetector(
        //     onTap: () => setState(() => _sendInviteEmail = !_sendInviteEmail),
        //     child: Row(
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         AnimatedContainer(
        //           duration: const Duration(milliseconds: 200),
        //           width: 20.w,
        //           height: 20.h,
        //           margin: EdgeInsets.only(top: 2.h, right: 10.w),
        //           decoration: BoxDecoration(
        //             color: _sendInviteEmail
        //                 ? AppColors.mainDarkBlueColor
        //                 : Colors.white,
        //             border: Border.all(
        //               color: AppColors.mainDarkBlueColor,
        //               width: 1.5,
        //             ),
        //             shape: BoxShape.circle,
        //           ),
        //           child: _sendInviteEmail
        //               ? Icon(Icons.check, size: 12.sp, color: Colors.white)
        //               : null,
        //         ),
        //         Expanded(
        //           child: Column(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             children: [
        //               Text(
        //                 'Send invite email with login credentials',
        //                 style: TextStyle(
        //                   fontFamily: FontFamilyHelper.cairo,
        //                   fontSize: 16.sp,
        //                   fontWeight: FontWeightHelper.bold,
        //                   color: AppColors.mainDarkBlueColor,
        //                 ),
        //               ),
        //               SizedBox(height: 2.h),
        //               Text(
        //                 'The user will receive an automated secure link to set up their internal profile.',
        //                 style: TextStyle(
        //                   fontFamily: FontFamilyHelper.cairo,
        //                   fontSize: 13.sp,
        //                   fontWeight: FontWeightHelper.medium,
        //                   color: AppColors.mainDarkBlueColor,
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ],
        SizedBox(height: 40.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AppTextButton(
              text: 'Cancel',
              onPressed: widget.onCancel,
              buttonMinSize: Size.zero,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              borderRadius: 10.r,
              backgroundColor: Colors.transparent,
              borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
              textStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 15.sp,
                fontWeight: FontWeightHelper.medium,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
            SizedBox(width: 8.w),
            // T028 (FR-029): in-button spinner — only the label is swapped for a
            // sized progress indicator; the button frame stays put. onPressed is
            // nulled while loading to block double submits.
            AppTextButton(
              text: widget.submitLabel,
              onPressed: widget.isLoading ? null : widget.onSubmit,
              isLoading: widget.isLoading,
              borderRadius: 8.r,
              buttonMinSize: Size.zero,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              textStyle: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 14.sp,
                fontWeight: FontWeightHelper.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
