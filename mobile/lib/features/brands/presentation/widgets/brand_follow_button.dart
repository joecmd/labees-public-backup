import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:labees/core/helpers/app_dialogs.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/themes/app_colors.dart';
import 'package:labees/core/themes/styles.dart';
import 'package:labees/core/widgets/app_text_button.dart';
import 'package:labees/core/widgets/sign_in_nudge_sheet.dart';
import 'package:labees/features/brands/presentation/cubits/brands_cubit.dart';
import 'package:labees/features/brands/presentation/cubits/brands_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';

// Brand follow button widget
// Part of Phase 7 — User Story 4: View & Manage Followed Brands

class BrandFollowButton extends StatefulWidget {
  const BrandFollowButton({
    super.key,
    required this.brandId,
    required this.isFollowing,
    this.isCompact = false,
    this.onError,
  });

  final String brandId;
  final bool isFollowing;
  final bool isCompact; // For use in list items
  final Function(String)? onError; // Callback for error handling

  @override
  State<BrandFollowButton> createState() => _BrandFollowButtonState();
}

class _BrandFollowButtonState extends State<BrandFollowButton> {
  late bool _currentFollowingState;

  @override
  void initState() {
    super.initState();
    _currentFollowingState = widget.isFollowing;
  }

  Future<void> _handlePressed() async {
    // Follow/unfollow is account-scoped. Keep the guest experience identical
    // to product favorites instead of sending an unauthenticated request that
    // fails with "access token is required".
    if (!await SharedPrefHelper.isLoggedIn()) {
      if (!mounted) return;
      await showSignInNudge(
        context,
        headline: 'Sign in to follow brands',
        message: 'Create an account or log in to follow your favorite brands.',
        onAuthenticated: () {
          if (!mounted) return;
          _submitFollowAction();
        },
      );
      return;
    }

    _submitFollowAction();
  }

  void _submitFollowAction() {
    if (!mounted) return;
    if (_currentFollowingState) {
      context.read<BrandsCubit>().unfollowBrand(widget.brandId);
    } else {
      context.read<BrandsCubit>().followBrand(widget.brandId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BrandsCubit, BrandsState>(
      listenWhen: (previous, current) =>
          (current is BrandsFollowSuccess || current is BrandsFollowError) &&
          (current is BrandsFollowSuccess
              ? current.brandId == widget.brandId
              : current is BrandsFollowError
              ? current.brandId == widget.brandId
              : false),
      listener: (context, state) {
        if (state is BrandsFollowSuccess && state.brandId == widget.brandId) {
          setState(() => _currentFollowingState = state.isFollowing);
        } else if (state is BrandsFollowError &&
            state.brandId == widget.brandId) {
          widget.onError?.call(state.message);
          AppDialogs.showDialogError(context, state.message);
        }
      },
      buildWhen: (previous, current) =>
          (current is BrandsFollowLoading ||
              current is BrandsFollowSuccess ||
              current is BrandsFollowError) &&
          (current is BrandsFollowLoading
              ? current.brandId == widget.brandId
              : current is BrandsFollowSuccess
              ? current.brandId == widget.brandId
              : current is BrandsFollowError
              ? current.brandId == widget.brandId
              : false),
      builder: (context, state) {
        final isLoading =
            state is BrandsFollowLoading && state.brandId == widget.brandId;

        if (widget.isCompact) {
          // For use in brand lists (BrandWidget, SmallBrandWidget)
          return AppTextButton(
            text: isLoading
                ? ''
                : (_currentFollowingState
                      ? context.tr(LocaleKeys.common_following)
                      : context.tr(LocaleKeys.common_follow)),
            textStyle: _currentFollowingState
                ? TextStyles.cairo14greyBlueMedium
                : TextStyles.cairo14WhiteMedium,
            borderRadius: 20,
            backgroundColor: _currentFollowingState
                ? AppColors.whiteColor
                : AppColors.mainDarkBlueColor,
            padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 20.w),
            borderSide: _currentFollowingState
                ? BorderSide(color: AppColors.mainDarkBlueColor, width: 1.5)
                : BorderSide.none,
            buttonMinSize: Size(0, 0),
            onPressed: isLoading ? null : () => _handlePressed(),
            child: isLoading
                ? SizedBox(
                    width: 16.sp,
                    height: 16.sp,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _currentFollowingState
                            ? AppColors.mainDarkBlueColor
                            : AppColors.whiteColor,
                      ),
                    ),
                  )
                : null,
          );
        } else {
          // For use in brand profile detail screen
          return AppTextButton(
            text: isLoading
                ? ''
                : (_currentFollowingState
                      ? context.tr(LocaleKeys.common_following)
                      : context.tr(LocaleKeys.common_follow)),
            textStyle: _currentFollowingState
                ? TextStyles.cairo14greyBlueMedium
                : TextStyles.cairo14WhiteMedium,
            borderRadius: 20,
            backgroundColor: _currentFollowingState
                ? AppColors.whiteColor
                : AppColors.mainDarkBlueColor,
            padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 20.w),
            borderSide: _currentFollowingState
                ? BorderSide(color: AppColors.mainDarkBlueColor, width: 1.5)
                : BorderSide.none,
            buttonMinSize: Size(double.maxFinite, 0),
            onPressed: isLoading ? null : () => _handlePressed(),
            child: isLoading
                ? SizedBox(
                    width: 20.sp,
                    height: 20.sp,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _currentFollowingState
                            ? AppColors.mainDarkBlueColor
                            : AppColors.whiteColor,
                      ),
                    ),
                  )
                : null,
          );
        }
      },
    );
  }
}
