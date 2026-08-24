import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';

class CategoryExpansionTile extends StatelessWidget {
  final CategoryModel category;
  final List<CategoryModel> subCategories;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAddSub;
  final ValueChanged<CategoryModel> onEditSub;
  final ValueChanged<CategoryModel> onDeleteSub;

  const CategoryExpansionTile({
    super.key,
    required this.category,
    required this.subCategories,
    required this.onEdit,
    required this.onDelete,
    required this.onAddSub,
    required this.onEditSub,
    required this.onDeleteSub,
  });

  /// Title shows both languages: "English - العربية". Falls back to the flat
  /// localized `content`, then the slug, when the bilingual object is absent.
  String _title(CategoryModel cat) {
    final c = cat.contentObject;
    if (c != null) {
      final en = c.en?.name?.trim() ?? '';
      final ar = c.ar?.name?.trim() ?? '';
      if (en.isNotEmpty && ar.isNotEmpty) return '$en - $ar';
      if (en.isNotEmpty) return en;
      if (ar.isNotEmpty) return ar;
    }
    return cat.content ?? cat.slug;
  }

  /// Subtitle shows the description in the active locale (fallback to the other
  /// language, then the slug).
  String _subtitle(BuildContext context, CategoryModel cat) {
    final c = cat.contentObject;
    if (c != null) {
      final isArabic = context.locale.languageCode == 'ar';
      final desc =
          (isArabic ? c.ar?.description : c.en?.description) ??
          c.en?.description ??
          c.ar?.description;
      if (desc != null && desc.trim().isNotEmpty) return desc;
    }
    return cat.slug;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      color: AppColors.whiteColor,
      elevation: 1,
      child: ExpansionTile(
        tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
        // FR-034: app-themed (non-purple) expand arrow + title in both states.
        iconColor: AppColors.mainDarkBlueColor,
        collapsedIconColor: AppColors.mainDarkBlueColor,
        textColor: AppColors.mainDarkBlueColor,
        collapsedTextColor: AppColors.mainDarkBlueColor,
        // FR-036: remove the default top/bottom divider lines on expansion.
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(_title(category), style: TextStyles.cairo16DarkBlueMedium),
        subtitle: Text(
          _subtitle(context, category),
          style: TextStyles.cairo14greyBlueRegular,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextButton(
              text: 'Edit',
              onPressed: onEdit,
              textStyle: TextStyles.cairo14DarkBlueMedium,
              backgroundColor: Colors.transparent,
              borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              buttonMinSize: const Size(0, 0),
              borderRadius: 6,
            ),
            Gap(8.w),
            AppTextButton(
              text: 'Delete',
              onPressed: onDelete,
              textStyle: TextStyles.cairo14WhiteMedium,
              backgroundColor: AppColors.redColor,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              buttonMinSize: const Size(0, 0),
              borderRadius: 6,
            ),
          ],
        ),
        children: [
          ...subCategories.map(
            (sub) => ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 32.w),
              title: Text(_title(sub), style: TextStyles.cairo14DarkBlueMedium),
              subtitle: Text(
                _subtitle(context, sub),
                style: TextStyles.cairo14greyBlueRegular,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 18.sp,
                      color: AppColors.mainDarkBlueColor,
                    ),
                    onPressed: () => onEditSub(sub),
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18.sp,
                      color: AppColors.redColor,
                    ),
                    onPressed: () => onDeleteSub(sub),
                    tooltip: 'Delete',
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 8.h),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppTextButton(
                text: 'admin_categories.add_sub'.tr(),
                onPressed: onAddSub,
                textStyle: TextStyles.cairo14DarkBlueMedium,
                backgroundColor: Colors.transparent,
                borderSide: BorderSide(color: AppColors.mainDarkBlueColor),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                buttonMinSize: const Size(0, 0),
                borderRadius: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
