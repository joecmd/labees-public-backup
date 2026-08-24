import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/field_validators.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/features/users/data/models/admin_detail_model.dart';

/// Info card for the admin edit screen. Read mode shows label/value rows; edit
/// mode swaps in form fields for Full Name, Email, Role (admin/customer), and
/// an optional Password reset (blank = unchanged). Mirrors CustomerInfoCard but
/// tailored to the admin's minimal fields.
class AdminInfoCard extends StatelessWidget {
  const AdminInfoCard({
    super.key,
    this.profile,
    required this.isEditing,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.passwordCtrl,
    required this.selectedRole,
    required this.onRoleSelected,
  });

  final AdminDetailModel? profile;
  final bool isEditing;
  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController passwordCtrl;
  final UserRole? selectedRole;
  final ValueChanged<UserRole?> onRoleSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account Information',
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 18.sp,
              fontWeight: FontWeightHelper.bold,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          SizedBox(height: 20.h),
          _row(
            label: 'Full Name',
            value: profile?.fullName ?? '—',
            field: isEditing
                ? AppTextFormField(
                    hintText: 'Full Name',
                    controller: nameCtrl,
                    validator: (v) =>
                        AddUserFieldValidators.name(v, 'Full Name'),
                  )
                : null,
          ),
          SizedBox(height: 16.h),
          _row(
            label: 'Email',
            value: profile?.email ?? '—',
            field: isEditing
                ? AppTextFormField(
                    hintText: 'Email',
                    controller: emailCtrl,
                    validator: AddUserFieldValidators.email,
                  )
                : null,
          ),
          SizedBox(height: 16.h),
          _row(
            label: 'Role',
            value: _roleLabel(profile?.role),
            field: isEditing ? _roleDropdown() : null,
          ),
          if (isEditing) ...[
            SizedBox(height: 16.h),
            _row(
              label: 'Reset Password',
              value: '',
              field: AppTextFormField(
                hintText: 'Leave blank to keep current password',
                controller: passwordCtrl,
                isObscure: true,
                // Optional: only validate when the admin actually typed one.
                validator: (v) {
                  if (v == null || v.isEmpty) return null;
                  return AddUserFieldValidators.password(v);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _roleDropdown() {
    return DropdownButtonFormField<UserRole>(
      initialValue: selectedRole,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
      items: const [
        DropdownMenuItem(value: UserRole.admin, child: Text('admin')),
        DropdownMenuItem(value: UserRole.customer, child: Text('customer')),
      ],
      onChanged: onRoleSelected,
    );
  }

  String _roleLabel(UserRole? role) => switch (role) {
    UserRole.admin => 'Admin',
    UserRole.superAdmin => 'Super Admin',
    UserRole.brandOwner => 'Brand Owner',
    UserRole.brandMember => 'Store Staff',
    UserRole.customer => 'Customer',
    null => '—',
  };

  Widget _row({required String label, required String value, Widget? field}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 13.sp,
            fontWeight: FontWeightHelper.medium,
            color: AppColors.greyBlueColor,
          ),
        ),
        SizedBox(height: 6.h),
        field ??
            Text(
              value,
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 15.sp,
                fontWeight: FontWeightHelper.medium,
                color: AppColors.mainDarkBlueColor,
              ),
            ),
      ],
    );
  }
}
