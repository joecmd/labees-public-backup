import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';

const Color _kTableBorderColor = Color(0xFFD1E5D9);
const Color _kTableHeaderBgColor = Color(0xFFF7FAFA);

/// Defines a single column in an [AppTable].
///
/// Exactly one of [fixedWidth] or [flex] must be provided.
class AppTableColumn<T> {
  final String label;

  /// Fixed pixel width, screenutil-scaled by the caller (e.g. `112.w`).
  final double? fixedWidth;

  /// Flex factor for [Expanded]. Mutually exclusive with [fixedWidth].
  final int? flex;

  /// Alignment of the header label text. Defaults to [TextAlign.start].
  final TextAlign headerAlign;

  /// Override the header cell text style.
  /// Defaults to [TextStyles.cairo14DarkBlueMedium].
  final TextStyle? headerStyle;

  /// Builds the cell widget for a given row item.
  final Widget Function(T item) cellBuilder;

  const AppTableColumn({
    required this.label,
    this.fixedWidth,
    this.flex,
    this.headerAlign = TextAlign.start,
    this.headerStyle,
    required this.cellBuilder,
  }) : assert(
         (fixedWidth == null) != (flex == null),
         'Exactly one of fixedWidth or flex must be provided.',
       );
}

/// A generic, reusable table widget for admin and vendor dashboard screens.
///
/// Usage (non-scrollable, inside an [Expanded]):
/// ```dart
/// Expanded(
///   child: AppTable<MyData>(
///     columns: [...],
///     items: myList,
///   ),
/// )
/// ```
///
/// Usage (inline inside a scroll view):
/// ```dart
/// SingleChildScrollView(
///   child: AppTable<MyData>(
///     columns: [...],
///     items: myList,
///     shrinkWrap: true,
///   ),
/// )
/// ```
class AppTable<T> extends StatelessWidget {
  final List<AppTableColumn<T>> columns;
  final List<T> items;

  /// Called when a row is tapped. If null, rows are not interactive.
  final void Function(T item)? onRowTap;

  /// When true, uses shrinkWrap + NeverScrollableScrollPhysics so the table
  /// can be embedded inside an existing scroll view.
  /// When false (default), wrap AppTable in an [Expanded].
  final bool shrinkWrap;

  /// Height of each data row. Defaults to `72.h`.
  final double? rowHeight;

  /// Height of the header row. Defaults to `52.h`.
  final double? headerHeight;

  /// Horizontal padding applied to both header and body rows.
  /// Defaults to `16.w`.
  final double? horizontalPadding;

  /// When true, renders animated shimmer placeholder rows instead of data.
  final bool isLoading;

  /// Number of shimmer rows to show while [isLoading] is true. Defaults to 5.
  final int loadingRowCount;

  /// Widget shown when [items] is empty and [isLoading] is false.
  /// Defaults to a centred "No data available" label.
  final Widget? emptyWidget;

  /// Optional widget rendered below the table body (e.g. a pagination row).
  final Widget? paginationWidget;

  /// Optional box shadows applied to the outer container.
  final List<BoxShadow>? boxShadow;

  /// Color of the horizontal divider line between rows.
  /// Defaults to [AppColors.offWhiteColor].
  final Color? rowDividerColor;

  /// Background color of the header row.
  /// Defaults to `Color(0xFFF7FAFA)`.
  final Color? headerBackgroundColor;

  /// When false, the outer container border is omitted.
  /// Useful for tables that are visually embedded without a surrounding box.
  final bool showOuterBorder;

  /// Background color applied to every row.
  /// Ignored when [rowColorBuilder] is provided.
  final Color? rowColor;

  /// Per-row background color based on the row index.
  /// Takes precedence over [rowColor].
  /// Use `(i) => i.isEven ? colorA : colorB` for zebra striping.
  final Color? Function(int index)? rowColorBuilder;

  const AppTable({
    super.key,
    required this.columns,
    required this.items,
    this.onRowTap,
    this.shrinkWrap = false,
    this.rowHeight,
    this.headerHeight,
    this.horizontalPadding,
    this.isLoading = false,
    this.loadingRowCount = 5,
    this.emptyWidget,
    this.paginationWidget,
    this.boxShadow,
    this.rowDividerColor,
    this.headerBackgroundColor,
    this.showOuterBorder = true,
    this.rowColor,
    this.rowColorBuilder,
  });

  double get _rowHeight => rowHeight ?? 72.h;
  double get _headerHeight => headerHeight ?? 52.h;
  double get _hPad => horizontalPadding ?? 16.w;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: showOuterBorder
            ? Border.all(color: _kTableBorderColor, width: 1)
            : null,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: boxShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          _buildBody(),
          if (paginationWidget != null) paginationWidget!,
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: _headerHeight,
      padding: EdgeInsets.symmetric(horizontal: _hPad),
      decoration: BoxDecoration(
        color: headerBackgroundColor ?? _kTableHeaderBgColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8.r),
          topRight: Radius.circular(8.r),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: columns.map(_buildHeaderCell).toList(),
      ),
    );
  }

  Widget _buildHeaderCell(AppTableColumn<T> col) {
    final text = Text(
      col.label,
      style: col.headerStyle ?? TextStyles.cairo14DarkBlueMedium,
      textAlign: col.headerAlign,
    );
    if (col.fixedWidth != null) {
      return SizedBox(width: col.fixedWidth, child: text);
    }
    return Expanded(flex: col.flex!, child: text);
  }

  Widget _buildBody() {
    if (isLoading) {
      final shimmerRows = Column(
        children: List.generate(
          loadingRowCount,
          (_) => _ShimmerRow(
            columns: columns as List<AppTableColumn<Object?>>,
            rowHeight: _rowHeight,
            horizontalPadding: _hPad,
            dividerColor: rowDividerColor ?? AppColors.offWhiteColor,
          ),
        ),
      );
      return shrinkWrap ? shimmerRows : Expanded(child: shimmerRows);
    }

    if (items.isEmpty) {
      final empty = SizedBox(
        height: _rowHeight * 3,
        child: Center(
          child:
              emptyWidget ??
              Text(
                'No data available',
                style: TextStyles.cairo14greyBlueRegular,
              ),
        ),
      );
      return shrinkWrap ? empty : Expanded(child: empty);
    }

    final listView = ListView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (_, index) => _buildRow(items[index], index),
    );

    return shrinkWrap ? listView : Expanded(child: listView);
  }

  Widget _buildRow(T item, int index) {
    final color = rowColorBuilder?.call(index) ?? rowColor;
    final row = Container(
      height: _rowHeight, // null = auto-size to tallest cell
      padding: EdgeInsets.symmetric(horizontal: _hPad),
      decoration: BoxDecoration(
        color: color,
        border: Border(
          top: BorderSide(
            color: rowDividerColor ?? AppColors.offWhiteColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: columns.map((col) => _buildBodyCell(col, item)).toList(),
      ),
    );

    if (onRowTap != null) {
      return InkWell(onTap: () => onRowTap!(item), child: row);
    }
    return row;
  }

  Widget _buildBodyCell(AppTableColumn<T> col, T item) {
    final cell = col.cellBuilder(item);
    if (col.fixedWidth != null) {
      return SizedBox(width: col.fixedWidth, child: cell);
    }
    return Expanded(flex: col.flex!, child: cell);
  }
}

/// Private animated shimmer row shown during loading state.
class _ShimmerRow extends StatefulWidget {
  final List<AppTableColumn<Object?>> columns;
  final double rowHeight;
  final double horizontalPadding;
  final Color dividerColor;

  const _ShimmerRow({
    required this.columns,
    required this.rowHeight,
    required this.horizontalPadding,
    required this.dividerColor,
  });

  @override
  State<_ShimmerRow> createState() => _ShimmerRowState();
}

class _ShimmerRowState extends State<_ShimmerRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        height: widget.rowHeight,
        padding: EdgeInsets.symmetric(horizontal: widget.horizontalPadding),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: widget.dividerColor, width: 1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: widget.columns.map(_buildPlaceholderCell).toList(),
        ),
      ),
    );
  }

  Widget _buildPlaceholderCell(AppTableColumn<Object?> col) {
    final placeholder = Container(
      height: 14.h,
      decoration: BoxDecoration(
        color: AppColors.offWhiteColor,
        borderRadius: BorderRadius.circular(4.r),
      ),
    );
    if (col.fixedWidth != null) {
      return SizedBox(
        width: col.fixedWidth,
        child: Padding(
          padding: EdgeInsets.only(right: 12.w),
          child: placeholder,
        ),
      );
    }
    return Expanded(
      flex: col.flex!,
      child: Padding(
        padding: EdgeInsets.only(right: 12.w),
        child: placeholder,
      ),
    );
  }
}
