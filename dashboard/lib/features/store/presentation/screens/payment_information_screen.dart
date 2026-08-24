import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/store/data/models/brand_payout_details_model.dart';
import 'package:labees_dashboard/features/store/presentation/cubits/store_cubit.dart';
import 'package:labees_dashboard/features/store/presentation/cubits/store_state.dart';

class PaymentInformationScreen extends StatelessWidget {
  const PaymentInformationScreen({super.key});

  static const String routePath = '/vendor/payment-information';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StoreCubit>(
      create: (_) => GetIt.instance<StoreCubit>()..loadPayoutDetails(),
      child: const _PayoutInformationView(),
    );
  }
}

class _PayoutInformationView extends StatelessWidget {
  const _PayoutInformationView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreCubit>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: MultiBlocListener(
        listeners: [
          BlocListener<StoreCubit, StoreState>(
            listenWhen: (_, state) => state.maybeWhen(
              payoutSaveSuccess: (_) => true,
              orElse: () => false,
            ),
            listener: (context, state) => state.whenOrNull(
              payoutSaveSuccess: (_) => AppNotifications.showSuccess(
                context,
                'vendor_payout.saved'.tr(),
              ),
            ),
          ),
          BlocListener<StoreCubit, StoreState>(
            listenWhen: (_, state) => state.maybeWhen(
              payoutSaveError: (_) => true,
              orElse: () => false,
            ),
            listener: (context, state) => state.whenOrNull(
              payoutSaveError: (message) =>
                  AppNotifications.showError(context, message),
            ),
          ),
        ],
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 32.h),
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 720.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'vendor_payout.title'.tr(),
                    style: TextStyles.changa35DarkBlueBold,
                  ),
                  Gap(4.h),
                  Text(
                    'vendor_payout.subtitle'.tr(),
                    style: TextStyles.cairo16GreyBlueRegular,
                  ),
                  Gap(28.h),
                  BlocBuilder<StoreCubit, StoreState>(
                    buildWhen: (_, state) => state.maybeWhen(
                      payoutLoading: () => true,
                      payoutSuccess: (_) => true,
                      payoutError: (_) => true,
                      payoutSaveSuccess: (_) => true,
                      orElse: () => false,
                    ),
                    builder: (context, state) => state.maybeWhen(
                      payoutLoading: () => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.mainDarkBlueColor,
                        ),
                      ),
                      payoutError: (message) => ErrorRetryWidget(
                        message: message,
                        onRetry: cubit.loadPayoutDetails,
                      ),
                      payoutSuccess: (details) => _PayoutForm(details: details),
                      payoutSaveSuccess: (details) =>
                          _PayoutForm(details: details),
                      orElse: () => const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PayoutForm extends StatelessWidget {
  final BrandPayoutDetailsModel? details;

  const _PayoutForm({required this.details});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreCubit>();
    return Form(
      key: cubit.payoutFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _VerificationStatus(verified: details?.verified ?? false),
          Gap(24.h),
          AppTextFormField(
            hintText: 'vendor_payout.bank_name'.tr(),
            controller: cubit.bankNameController,
            validator: _required,
          ),
          Gap(16.h),
          AppTextFormField(
            hintText: 'vendor_payout.account_name'.tr(),
            controller: cubit.accountNameController,
            validator: _required,
          ),
          Gap(16.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 560;
              final iban = AppTextFormField(
                hintText: 'vendor_payout.iban'.tr(),
                controller: cubit.ibanController,
                textInputAction: TextInputAction.next,
                validator: (_) => null,
              );
              final fawran = AppTextFormField(
                hintText: 'vendor_payout.fawran'.tr(),
                controller: cubit.fawranController,
                validator: (_) {
                  if (cubit.ibanController.text.trim().isEmpty &&
                      cubit.fawranController.text.trim().isEmpty) {
                    return 'vendor_payout.iban_or_fawran'.tr();
                  }
                  return null;
                },
              );
              if (narrow) {
                return Column(children: [iban, Gap(16.h), fawran]);
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: iban),
                  Gap(16.w),
                  Expanded(child: fawran),
                ],
              );
            },
          ),
          Gap(24.h),
          BlocBuilder<StoreCubit, StoreState>(
            buildWhen: (_, state) => state.maybeWhen(
              payoutSaveLoading: () => true,
              payoutSaveSuccess: (_) => true,
              payoutSaveError: (_) => true,
              orElse: () => false,
            ),
            builder: (context, state) {
              final loading = state.maybeWhen(
                payoutSaveLoading: () => true,
                orElse: () => false,
              );
              return AppTextButton(
                text: 'vendor_payout.save'.tr(),
                prefixIcon: Icon(
                  Icons.save_outlined,
                  color: Colors.white,
                  size: 18.sp,
                ),
                isLoading: loading,
                onPressed: loading ? null : cubit.savePayoutDetails,
                buttonMinSize: Size(0, 46.h),
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
                textStyle: TextStyles.cairo14WhiteBold,
              );
            },
          ),
        ],
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'vendor_payout.required'.tr();
    }
    return null;
  }
}

class _VerificationStatus extends StatelessWidget {
  final bool verified;

  const _VerificationStatus({required this.verified});

  @override
  Widget build(BuildContext context) {
    final color = verified
        ? AppColors.approvedBadgeText
        : AppColors.pendingBadgeText;
    final background = verified
        ? AppColors.approvedBadgeBg
        : AppColors.pendingBadgeBg;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            verified ? Icons.verified_outlined : Icons.schedule_outlined,
            size: 20.sp,
            color: color,
          ),
          Gap(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (verified
                          ? 'vendor_payout.verified'
                          : 'vendor_payout.pending')
                      .tr(),
                  style: TextStyles.cairo14DarkBlueBold.copyWith(color: color),
                ),
                Gap(2.h),
                Text(
                  'vendor_payout.verification_hint'.tr(),
                  style: TextStyles.cairo12DarkBlueRegular,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
