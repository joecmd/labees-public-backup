import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees/features/profile/presentation/cubits/profile_state.dart';

class ProfileText extends StatelessWidget {
  const ProfileText({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      buildWhen: (previous, current) =>
          current is GetProfileSuccess || current is UpdateProfileSuccess,
      builder: (context, state) {
        return Column(
          children: [
            Text(
              SharedPrefHelper.user.fullName,
              style: TextStyles.cairo22DarkBlueBold,
            ),
            Text(
              SharedPrefHelper.user.email,
              style: TextStyles.cairo16GreyBlueRegular,
            ),
          ],
        );
      },
    );
  }
}
