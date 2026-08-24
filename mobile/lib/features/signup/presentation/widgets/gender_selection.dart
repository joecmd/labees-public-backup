import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/features/signup/presentation/cubits/signup_cubit.dart';

class GenderSelection extends StatefulWidget {
  const GenderSelection({super.key});

  @override
  State<GenderSelection> createState() => _GenderSelectionState();
}

class _GenderSelectionState extends State<GenderSelection> {
  bool isMaleSelected = false;

  @override
  void initState() {
    super.initState();
    isMaleSelected = context.read<SignupCubit>().signupGender == Gender.male;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(LocaleKeys.auth_whatGender),
          style: TextStyles.cairo15DarkBlueRegular,
        ),
        Gap(8.h),
        Row(
          children: [
            Expanded(
              child: AppTextButton(
                textStyle: isMaleSelected
                    ? TextStyles.cairo15WhiteRegular
                    : TextStyles.cairo15DarkBlueRegular,
                backgroundColor: isMaleSelected
                    ? AppColors.mainDarkBlueColor
                    : AppColors.whiteColor,
                borderSide: BorderSide(
                  color: AppColors.mainDarkBlueColor,
                  width: 1.3,
                ),
                onPressed: isMaleSelected
                    ? null
                    : () {
                        setState(() {
                          context.read<SignupCubit>().signupGender =
                              Gender.male;
                          isMaleSelected = true;
                        });
                      },
                text: context.tr(LocaleKeys.auth_genderMale),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Text(
                context.tr(LocaleKeys.common_or),
                style: TextStyles.cairo24DarkBlueSemiBold,
              ),
            ),
            Expanded(
              child: AppTextButton(
                textStyle: isMaleSelected
                    ? TextStyles.cairo15DarkBlueRegular
                    : TextStyles.cairo15WhiteRegular,
                backgroundColor: isMaleSelected
                    ? AppColors.whiteColor
                    : AppColors.mainDarkBlueColor,
                borderSide: BorderSide(
                  color: AppColors.mainDarkBlueColor,
                  width: 1.3,
                ),
                onPressed: isMaleSelected
                    ? () {
                        setState(() {
                          context.read<SignupCubit>().signupGender =
                              Gender.female;
                          isMaleSelected = false;
                        });
                      }
                    : null,
                text: context.tr(LocaleKeys.auth_genderFemale),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
