import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/localization/app_languages.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/network/dio_client.dart';
import 'package:labees/core/screens/bottom_navigation_bar_screen.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/labees_app_bar.dart';
import 'package:labees/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees/features/profile/presentation/cubits/profile_state.dart';
import 'package:labees/features/profile/presentation/widgets/lists/languages_list.dart';

@RoutePage()
class SelectLanguageScreen extends StatelessWidget implements AutoRouteWrapper {
  const SelectLanguageScreen({super.key});
  static const String path = '/select-language';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ProfileCubit>(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) => current is LanguageSuccess,
          listener: (context, state) {
            state.whenOrNull(
              languageSuccess: (selectedLanguage) {
                DioClient.changeLanguage(selectedLanguage);
                context.setLocale(
                  AppLanguages.getLanguageLocale(selectedLanguage),
                );
                context.router.popUntil((route) => false);
                context.router.pushPath(BottomNavigationBarScreen.path);
              },
            );
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                LabeesAppBar(
                  title: context.tr(LocaleKeys.profile_language_selectLanguage),
                ),
                Gap(16.h),
                Expanded(
                  child: LanguagesList(
                    initiallySelectedLanguageCode: context.locale.languageCode,
                  ),
                ),
                Gap(16.h),
                AppTextButton(
                  text: context.tr(LocaleKeys.common_saveChanges),
                  onPressed: () {
                    context.read<ProfileCubit>().selectLanguage();
                  },
                  textStyle: TextStyles.cairo14WhiteBold,
                  borderRadius: 50,
                  buttonMinSize: Size(double.maxFinite, 44.h),
                ),
                Gap(16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
