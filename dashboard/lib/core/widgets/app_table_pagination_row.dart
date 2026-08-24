import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';

/// Pagination control row matching the Figma design.
///
/// Shows page numbers with prev/next arrows. The active page is
/// highlighted with [AppColors.mainDarkBlueColor] background.
/// Page items are computed dynamically from [currentPage] and [totalPages]:
/// always shows page 1, the neighbours of current page, and the last page,
/// inserting an ellipsis slot (`null`) wherever there is a gap > 1.
class AppTablePaginationRow extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;
  final String resultsLabel;

  const AppTablePaginationRow({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    required this.resultsLabel,
  });

  /// Returns a sorted list where `null` marks an ellipsis slot.
  List<int?> _pageItems() {
    final clampedTotal = totalPages < 1 ? 1 : totalPages;
    final clampedCurrent = currentPage.clamp(1, clampedTotal);

    final pages = <int>{
      1,
      if (clampedCurrent - 1 > 1) clampedCurrent - 1,
      clampedCurrent,
      if (clampedCurrent + 1 < clampedTotal) clampedCurrent + 1,
      clampedTotal,
    };

    final sorted = pages.toList()..sort();
    final result = <int?>[];
    for (int i = 0; i < sorted.length; i++) {
      if (i > 0 && sorted[i] - sorted[i - 1] > 1) result.add(null);
      result.add(sorted[i]);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final items = _pageItems();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          Text(
            resultsLabel,
            style: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 12.sp,
              fontWeight: FontWeightHelper.bold,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
          const Spacer(),
          Container(
            height: 48.h,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.mainDarkBlueColor),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PaginationButton(
                  onTap: currentPage > 1
                      ? () => onPageChanged(currentPage - 1)
                      : null,
                  child: Icon(
                    Icons.chevron_left,
                    size: 18.sp,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                ..._buildPageButtons(items),
                _PaginationButton(
                  onTap: currentPage < totalPages
                      ? () => onPageChanged(currentPage + 1)
                      : null,
                  child: Icon(
                    Icons.chevron_right,
                    size: 18.sp,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPageButtons(List<int?> items) {
    final widgets = <Widget>[];
    for (final item in items) {
      widgets.add(_buildDivider());
      if (item == null) {
        widgets.add(
          _PaginationButton(
            onTap: null,
            child: Text(
              '...',
              style: TextStyle(
                fontFamily: FontFamilyHelper.cairo,
                fontSize: 16.sp,
                fontWeight: FontWeightHelper.bold,
                color: AppColors.greyBlueColor,
              ),
            ),
          ),
        );
      } else {
        widgets.add(
          _PageButton(
            page: item,
            isActive: currentPage == item,
            onTap: () => onPageChanged(item),
          ),
        );
      }
    }
    widgets.add(_buildDivider());
    return widgets;
  }

  Widget _buildDivider() {
    return SizedBox(
      height: 48.h,
      child: VerticalDivider(
        color: AppColors.mainDarkBlueColor.withValues(alpha: 0.3),
        thickness: 0.5,
        width: 0,
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  final int page;
  final bool isActive;
  final VoidCallback? onTap;

  const _PageButton({
    required this.page,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _PaginationButton(
      isActive: isActive,
      onTap: onTap,
      child: Text(
        '$page',
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 16.sp,
          fontWeight: FontWeightHelper.bold,
          color: isActive ? AppColors.whiteColor : AppColors.greyBlueColor,
        ),
      ),
    );
  }
}

class _PaginationButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool isActive;

  const _PaginationButton({
    required this.child,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 42.w,
        height: 46.h,
        color: isActive ? AppColors.mainDarkBlueColor : Colors.transparent,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
