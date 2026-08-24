import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';

/// Unified sidebar navigation item model used by both vendor and admin sidebars.
class SidebarItem {
  final IconData icon;
  final String label;
  final String routePath;
  final bool hasSubItems;
  final bool enabled;

  const SidebarItem({
    required this.icon,
    required this.label,
    required this.routePath,
    this.hasSubItems = false,
    this.enabled = true,
  });
}

/// Shared sidebar navigation row widget used by both vendor and admin sidebars.
class SidebarNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final bool enabled;
  final VoidCallback onTap;

  const SidebarNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color itemColor = enabled
        ? AppColors.mainDarkBlueColor
        : AppColors.greyBlueColor.withValues(alpha: 0.5);

    return InkWell(
      onTap: enabled ? onTap : null,
      mouseCursor: enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 15.h),
        decoration: BoxDecoration(
          color: isActive && enabled
              ? AppColors.sidebarActiveItemBg
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            FaIcon(icon, size: 18.sp, color: itemColor),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: TextStyles.cairo16DarkBlueMedium.copyWith(
                  color: itemColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
