import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/models/category_model.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/cubits/home_state.dart';

class ExploreCategoryList extends StatelessWidget {
  const ExploreCategoryList({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32.h,
      child: BlocBuilder<HomeCubit, HomeState>(
        buildWhen: (previous, current) =>
            current is HomeCategoriesLoaded ||
            current is HomeCategoriesLoading ||
            current is HomeCategoriesError,
        builder: (context, state) {
          return state.maybeWhen(
            categoriesError: (message) => SizedBox.shrink(),
            orElse: () => Center(
              child: CircularProgressIndicator(
                color: AppColors.mainDarkBlueColor,
              ),
            ),
            categoriesLoaded: (categoriesData) {
              final categories = List<CategoryModel>.of(
                categoriesData.mainCategories ?? const [],
              )..removeWhere((category) {
                  final slug = category.slug?.trim().toLowerCase();
                  return category.isActive == false ||
                      slug == 'test' ||
                      slug == 'yumm';
                });
              if (categories.isNotEmpty &&
                  categories.first.content != context.tr(LocaleKeys.home_all)) {
                categories.insert(
                  0,
                  CategoryModel(
                    id: null,
                    content: context.tr(LocaleKeys.home_all),
                  ),
                );
              }
              return _WidgetListView(categories: categories);
            },
          );
        },
      ),
    );
  }
}

class _WidgetListView extends StatefulWidget {
  const _WidgetListView({required this.categories});

  final List<CategoryModel> categories;

  @override
  State<_WidgetListView> createState() => _WidgetListViewState();
}

class _WidgetListViewState extends State<_WidgetListView> {
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: widget.categories.length,
      itemBuilder: (context, index) {
        final category = widget.categories[index];
        final isSelected =
            category.id == context.read<HomeCubit>().selectedParentCategoryId;
        return AppTextButton(
          text: category.content ?? '',
          textStyle: isSelected
              ? TextStyles.cairo14greyBlueMedium
              : TextStyles.cairo14WhiteMedium,
          borderRadius: 100,
          backgroundColor: isSelected
              ? AppColors.whiteColor
              : AppColors.mainDarkBlueColor,
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 24.w),
          borderSide: isSelected
              ? BorderSide(color: AppColors.mainDarkBlueColor, width: 1.5)
              : BorderSide.none,
          buttonMinSize: Size(0, 0),
          onPressed: () {
            setState(() {
              context.read<HomeCubit>().selectCategory(
                widget.categories,
                parentCategoryId: category.id,
              );
            });
          },
        );
      },
      separatorBuilder: (BuildContext context, int index) => Gap(8.w),
    );
  }
}
