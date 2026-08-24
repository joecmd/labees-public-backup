import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/categories/presentation/screens/categories_management_screen.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_state.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_form_widgets.dart';

/// Vendor form section 05 — Store Sections.
/// Owns the checkbox selection state; reports changes via [onChanged].
class AddNewUserStoreSectionsWidget extends StatefulWidget {
  const AddNewUserStoreSectionsWidget({super.key, required this.onChanged});

  final ValueChanged<List<String>> onChanged;

  @override
  State<AddNewUserStoreSectionsWidget> createState() =>
      _AddNewUserStoreSectionsWidgetState();
}

class _AddNewUserStoreSectionsWidgetState
    extends State<AddNewUserStoreSectionsWidget> {
  List<String> _selectedIds = [];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AddNewUserSectionTitle(number: '05', title: 'Store Sections'),
        Gap(16.h),
        BlocBuilder<UsersCubit, UsersState>(
          buildWhen: (_, curr) => curr.maybeWhen(
            loadMainCategoriesLoading: () => true,
            loadMainCategoriesSuccess: (_) => true,
            loadMainCategoriesError: (_) => true,
            orElse: () => false,
          ),
          builder: (context, state) => state.maybeWhen(
            loadMainCategoriesLoading: () =>
                const Center(child: CircularProgressIndicator()),
            loadMainCategoriesError: (message) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: TextStyle(color: AppColors.redColor, fontSize: 14.sp),
                ),
                Gap(8.h),
                AppTextButton(
                  text: 'Retry',
                  onPressed: () =>
                      context.read<UsersCubit>().loadMainCategories(),
                  borderRadius: 8.r,
                  buttonMinSize: const Size(0, 0),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  textStyle: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 14.sp,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            loadMainCategoriesSuccess: (categories) => categories.isEmpty
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Text(
                      'add_user.sections_empty'.tr(),
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 14.sp,
                        color: AppColors.greyBlueColor,
                      ),
                    ),
                  )
                : Column(
                    children: categories.map((cat) {
                      final isSelected = _selectedIds.contains(cat.id);
                      return CheckboxListTile(
                        value: isSelected,
                        activeColor: AppColors.mainDarkBlueColor,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.symmetric(vertical: 4.h),
                        title: Text(
                          cat.content ?? cat.slug,
                          style: TextStyle(
                            fontFamily: FontFamilyHelper.changa,
                            fontSize: 18.sp,
                            fontWeight: FontWeightHelper.bold,
                            color: AppColors.mainDarkBlueColor,
                          ),
                        ),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedIds = [..._selectedIds, cat.id];
                            } else {
                              _selectedIds = _selectedIds
                                  .where((id) => id != cat.id)
                                  .toList();
                            }
                          });
                          widget.onChanged(_selectedIds);
                        },
                      );
                    }).toList(),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
        ),
        Gap(16.h),
        Row(
          children: [
            // TODO(#006): "Add new section" is a no-op pending its own flow;
            // sections are currently chosen via the multi-select above. Kept
            // (commented) instead of deleted per the feature comment-out convention.
            // Expanded(
            //   child: AppTextButton(
            //     text: 'Add new section',
            //     onPressed: () {},
            //     borderRadius: 10.r,
            //     buttonMinSize: Size(double.infinity, 0),
            //     padding: EdgeInsets.symmetric(vertical: 20.h),
            //     textStyle: TextStyle(
            //       fontFamily: FontFamilyHelper.cairo,
            //       fontSize: 16.sp,
            //       fontWeight: FontWeightHelper.medium,
            //       color: Colors.white,
            //     ),
            //   ),
            // ),
            // Gap(24.w),
            Expanded(
              child: AppTextButton(
                text: 'add_user.manage_categories'.tr(),
                onPressed: () =>
                    context.go(CategoriesManagementScreen.routePath),
                borderRadius: 10.r,
                buttonMinSize: Size(double.infinity, 0),
                padding: EdgeInsets.symmetric(vertical: 16.h),
                backgroundColor: Colors.transparent,
                borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
                textStyle: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 16.sp,
                  fontWeight: FontWeightHelper.medium,
                  color: AppColors.mainDarkBlueColor,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
