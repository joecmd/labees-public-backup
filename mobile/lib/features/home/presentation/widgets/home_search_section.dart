import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/widgets/app_text_form_field.dart';
import 'package:labees/features/home/presentation/cubits/home_cubit.dart';
import 'package:labees/features/home/presentation/screens/home_search_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';

class HomeSearchSection extends StatelessWidget {
  const HomeSearchSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 40.w),
      child: Hero(
        tag: kHomeSearchTag,
        child: Material(
          type: MaterialType.transparency,
          child: AppTextFormField(
            // No controller: this bar is read-only and only navigates on tap,
            // so it must always show the hint — never the shared controller's
            // leftover text (e.g. a stale "test" query typed earlier).
            hintText: context.tr(LocaleKeys.home_search),
            preffixWidget: Icon(
              CupertinoIcons.search,
              size: 24.sp,
              color: AppColors.mainDarkBlueColor,
            ),
            borderRadius: 200,
            readOnly: true,
            onTap: () {
              // The controller is static/shared — make sure no stale text
              // (e.g. a leftover "test" query) shows on the Home bar.
              HomeCubit.searchController.clear();
              context.router.pushPath(HomeSearchScreen.path);
            },
            validator: (value) {
              return null;
            },
          ),
        ),
      ),
    );
  }
}
