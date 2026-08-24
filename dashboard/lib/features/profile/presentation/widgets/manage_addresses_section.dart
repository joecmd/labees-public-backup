import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:labees_dashboard/core/localization/locale_keys.g.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/core/widgets/error_retry_widget.dart';
import 'package:labees_dashboard/features/profile/data/models/address_model.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:labees_dashboard/features/profile/presentation/cubits/profile_state.dart';
import 'package:labees_dashboard/features/profile/presentation/widgets/edit_profile_field.dart';

void _showAddressDialog(BuildContext context, {AddressModel? address}) {
  context.read<ProfileCubit>().prepareAddressForm(
    isEdit: address != null,
    city: address?.city,
    street: address?.street,
    buildingNumber: address?.buildingNumber,
    floor: address?.floor,
  );
  showDialog(
    context: context,
    builder: (_) => BlocProvider.value(
      value: context.read<ProfileCubit>(),
      child: _AddressFormDialog(address: address),
    ),
  );
}

class ManageAddressesSection extends StatelessWidget {
  const ManageAddressesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Manage Addresses'),
        BlocBuilder<ProfileCubit, ProfileState>(
          buildWhen: (_, curr) =>
              curr is ProfileAddressesLoading ||
              curr is ProfileAddressesSuccess ||
              curr is ProfileAddressesError,
          builder: (context, state) {
            if (state is ProfileAddressesLoading) {
              return Padding(
                padding: EdgeInsets.all(24.r),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              );
            }
            if (state is ProfileAddressesError) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: ErrorRetryWidget(
                  message: state.message,
                  onRetry: () =>
                      context.read<ProfileCubit>().loadAddresses(),
                ),
              );
            }
            final addresses = state.maybeWhen(
              orElse: () => <AddressModel>[],
              addressesSuccess: (list) => list,
            );
            if (addresses.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
                child: Text(
                  context.tr(LocaleKeys.profile_addresses_empty),
                  style: TextStyles.cairo16BlackMedium,
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: addresses.length,
              separatorBuilder: (_, _) => Gap(8.h),
              itemBuilder: (context, index) =>
                  _AddressCard(address: addresses[index]),
            );
          },
        ),
        Gap(12.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: AppTextButton(
            text: 'Add New Address',
            onPressed: () => _showAddressDialog(context),
            backgroundColor: Colors.transparent,
            borderRadius: 8.r,
            buttonMinSize: const Size(0, 0),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            textStyle: TextStyle(
              fontFamily: FontFamilyHelper.cairo,
              fontSize: 14.sp,
              fontWeight: FontWeightHelper.bold,
              color: AppColors.mainDarkBlueColor,
            ),
          ),
        ),
        Gap(8.h),
      ],
    );
  }
}

class _AddressCard extends StatelessWidget {
  final AddressModel address;

  const _AddressCard({required this.address});

  @override
  Widget build(BuildContext context) {
    final city = address.city?.trim();
    final street = address.street?.trim();
    final buildingNumber = address.buildingNumber?.trim();
    final floor = address.floor?.trim();
    final locationParts = [
      if (city?.isNotEmpty == true) city!,
      if (street?.isNotEmpty == true) street!,
    ];
    final locationLabel = locationParts.isEmpty
        ? context.tr(LocaleKeys.profile_address_fallback)
        : locationParts.join(', ');

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.greyBlueColor.withValues(alpha: 0.3),
        ),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  locationLabel,
                  style: TextStyles.cairo16DarkBlueMedium,
                ),
                if (buildingNumber?.isNotEmpty == true ||
                    floor?.isNotEmpty == true) ...[
                  Gap(2.h),
                  Text(
                    [
                      if (buildingNumber?.isNotEmpty == true)
                        'Bldg $buildingNumber',
                      if (floor?.isNotEmpty == true) 'Floor $floor',
                    ].join(', '),
                    style: TextStyles.cairo16GreyBlueRegular,
                  ),
                ],
                if (address.isDefault) ...[
                  Gap(4.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mainDarkBlueColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      'Default',
                      style: TextStyle(
                        fontFamily: FontFamilyHelper.cairo,
                        fontSize: 12.sp,
                        fontWeight: FontWeightHelper.medium,
                        color: AppColors.mainDarkBlueColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  Icons.edit_outlined,
                  size: 20.sp,
                  color: AppColors.greyBlueColor,
                ),
                onPressed: () =>
                    _showAddressDialog(context, address: address),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Gap(4.w),
              IconButton(
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20.sp,
                  color: Colors.red,
                ),
                onPressed: () => _confirmDelete(context, address.id),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String addressId) {
    showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Address'),
        content: Text(context.tr(LocaleKeys.profile_address_delete_confirm)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.greyBlueColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true && context.mounted) {
        context.read<ProfileCubit>().deleteAddress(addressId);
      }
    });
  }
}

class _AddressFormDialog extends StatefulWidget {
  final AddressModel? address;

  const _AddressFormDialog({this.address});

  @override
  State<_AddressFormDialog> createState() => _AddressFormDialogState();
}

class _AddressFormDialogState extends State<_AddressFormDialog> {
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    _isDefault = widget.address?.isDefault ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (_, curr) =>
          curr is ProfileAddressSaveSuccess || curr is ProfileAddressSaveError,
      listener: (context, state) {
        state.whenOrNull(
          addressSaveSuccess: () => Navigator.of(context).pop(),
        );
      },
      child: AlertDialog(
        title: Text(
          widget.address == null ? 'Add Address' : 'Edit Address',
          style: TextStyle(
            fontFamily: FontFamilyHelper.cairo,
            fontSize: 18.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
        content: SizedBox(
          width: 400.w,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EditProfileField(
                  label: 'City',
                  hintText: 'Enter city',
                  controller: cubit.cityController,
                ),
                Gap(12.h),
                EditProfileField(
                  label: 'Street',
                  hintText: 'Enter street',
                  controller: cubit.streetController,
                ),
                Gap(12.h),
                EditProfileField(
                  label: 'Building Number',
                  hintText: 'Optional',
                  controller: cubit.buildingNumberController,
                ),
                Gap(12.h),
                EditProfileField(
                  label: 'Floor',
                  hintText: 'Optional',
                  controller: cubit.floorController,
                ),
                Gap(12.h),
                Row(
                  children: [
                    Switch(
                      value: _isDefault,
                      activeThumbColor: AppColors.mainDarkBlueColor,
                      onChanged: (val) => setState(() => _isDefault = val),
                    ),
                    Gap(8.w),
                    Text(
                      'Set as default address',
                      style: TextStyles.cairo16BlackMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.greyBlueColor),
            ),
          ),
          BlocBuilder<ProfileCubit, ProfileState>(
            buildWhen: (_, curr) =>
                curr is ProfileAddressSaveLoading ||
                curr is ProfileAddressSaveSuccess ||
                curr is ProfileAddressSaveError,
            builder: (context, state) {
              final isLoading = state.maybeWhen(
                orElse: () => false,
                addressSaveLoading: () => true,
              );
              return AppTextButton(
                text: isLoading ? 'Saving…' : 'Save',
                onPressed: isLoading
                    ? null
                    : () => cubit.saveAddress(
                          addressId: widget.address?.id,
                          isDefault: _isDefault,
                        ),
                borderRadius: 8.r,
                buttonMinSize: const Size(0, 0),
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 10.h,
                ),
                textStyle: TextStyle(
                  fontFamily: FontFamilyHelper.cairo,
                  fontSize: 14.sp,
                  fontWeight: FontWeightHelper.bold,
                  color: Colors.white,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 16.h,
        bottom: 8.h,
      ),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: FontFamilyHelper.cairo,
          fontSize: 18.sp,
          fontWeight: FontWeightHelper.bold,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
    );
  }
}
