import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/helpers/app_dialogs.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/styles.dart';
import '../../../../core/widgets/app_section_item.dart';
import '../../../../core/widgets/app_section_with_header.dart';
import '../../../addresses/data/models/address_model.dart';
import '../cubits/checkout_cubit.dart';
import '../cubits/checkout_state.dart';
import 'add_edit_address_dialog.dart';

class ShippingAddressSection extends StatelessWidget {
  const ShippingAddressSection({super.key});

  /// Some older/imported addresses have placeholder junk saved in fields
  /// ("N/A", "null", "-", "undefined"). Treat those as empty so they never
  /// surface to the customer in the address list.
  static String? _clean(String? value) {
    final v = value?.trim();
    if (v == null || v.isEmpty) return null;
    const junk = {'n/a', 'na', 'null', 'undefined', '-', '—', '.'};
    if (junk.contains(v.toLowerCase())) return null;
    return v;
  }

  Future<void> _showAddEditDialog(
    BuildContext context, {
    AddressModel? address,
  }) async {
    final cubit = context.read<CheckoutCubit>();
    final succeeded = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AddEditAddressDialog(
        address: address,
        onCreate: cubit.createAddress,
        onUpdate: cubit.updateAddress,
      ),
    );
    if (succeeded == true && context.mounted) {
      _showSuccess(
        context,
        address == null
            ? LocaleKeys.checkout_addressAddedSuccessfully
            : LocaleKeys.checkout_addressUpdatedSuccessfully,
      );
    }
  }

  Future<void> _showDeleteConfirmation(
    BuildContext context,
    String addressId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.whiteColor,
        title: Text(
          context.tr(LocaleKeys.checkout_deleteAddress),
          style: TextStyles.cairo18DarkBlueSemiBold,
        ),
        content: Text(
          context.tr(LocaleKeys.checkout_deleteAddressConfirm),
          style: TextStyles.cairo15DarkBlueRegular,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              context.tr(LocaleKeys.common_cancel),
              style: TextStyles.cairo15DarkBlueRegular,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              context.tr(LocaleKeys.checkout_delete),
              style: TextStyles.cairo15DarkBlueRegular.copyWith(
                color: AppColors.redColor,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final succeeded = await context.read<CheckoutCubit>().deleteAddress(
      addressId,
    );
    if (succeeded && context.mounted) {
      _showSuccess(context, LocaleKeys.checkout_addressDeletedSuccessfully);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CheckoutCubit, CheckoutState>(
      buildWhen: (previous, current) =>
          current is LoadingAddresses ||
          current is AddressesLoaded ||
          current is AddressError,
      listenWhen: (previous, current) => current is AddressError,
      listener: (context, state) {
        state.maybeWhen(
          addressError: (message) {
            AppDialogs.showDialogError(context, context.tr(message));
          },
          orElse: () {},
        );
      },
      builder: (context, state) {
        return state.maybeWhen(
          loadingAddresses: () => AppSectionWithHeader(
            sectionName: context.tr(LocaleKeys.checkout_shippingAddress),
            children: [
              Padding(
                padding: EdgeInsets.all(20.h),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
              ),
              AppSectionItem(
                title: context.tr(LocaleKeys.checkout_addNewAddress),
                prefixIcon: Icons.add,
                trailingWidget: SizedBox(),
                onTap: () => _showAddEditDialog(context),
              ),
            ],
          ),
          addressesLoaded: (addresses, selectedAddress) {
            final addressWidgets = addresses.map((address) {
              final isSelected = selectedAddress?.id == address.id;
              // Clean every field so placeholder junk ("N/A", "null", …) never
              // reaches the UI.
              final label = _clean(address.label);
              final area = _clean(address.area);
              final street = _clean(address.street);
              final buildingNumber = _clean(address.buildingNumber);
              final floor = _clean(address.floor);
              final directions = _clean(address.directions);
              final zone = _clean(address.zone);
              final city = _clean(address.city);
              // Title = the address name (Home/Work) with a fallback; subtitle =
              // a populated one-line summary of the real saved fields.
              final title =
                  label ??
                  area ??
                  street ??
                  context.tr(LocaleKeys.checkout_addressFallback);
              final parts = <String>[
                ?area,
                ?street,
                ?buildingNumber,
                ?floor,
                ?directions,
                ?zone,
                ?city,
              ];
              return AppSectionItem(
                title: title,
                subtitle: parts.isEmpty ? '—' : parts.join(' · '),
                prefixIcon: Icons.location_on_outlined,
                trailingWidget: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected)
                      Icon(
                        Icons.check_circle,
                        color: AppColors.mainDarkBlueColor,
                        size: 20.sp,
                      ),
                    if (isSelected) Gap(8.w),
                    // Edit button
                    IconButton(
                      icon: Icon(Icons.edit_outlined, size: 20.sp),
                      onPressed: () =>
                          _showAddEditDialog(context, address: address),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                    Gap(8.w),
                    // Delete button
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        size: 20.sp,
                        color: AppColors.redColor,
                      ),
                      onPressed: address.id == null
                          ? null
                          : () => _showDeleteConfirmation(context, address.id!),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ],
                ),
                onTap: () => context.read<CheckoutCubit>().selectAddress(
                  address,
                  addresses,
                ),
              );
            }).toList();

            return AppSectionWithHeader(
              sectionName: context.tr(LocaleKeys.checkout_shippingAddress),
              children: [
                ...addressWidgets,
                AppSectionItem(
                  title: context.tr(LocaleKeys.checkout_addNewAddress),
                  prefixIcon: Icons.add,
                  trailingWidget: SizedBox(),
                  onTap: () => _showAddEditDialog(context),
                ),
              ],
            );
          },
          addressError: (message) => AppSectionWithHeader(
            sectionName: context.tr(LocaleKeys.checkout_shippingAddress),
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Column(
                  children: [
                    Text(
                      context.tr(message),
                      textAlign: TextAlign.center,
                      style: TextStyles.cairo14greyBlueRegular,
                    ),
                    TextButton(
                      onPressed: () =>
                          context.read<CheckoutCubit>().fetchAddresses(),
                      child: Text(context.tr(LocaleKeys.common_retry)),
                    ),
                  ],
                ),
              ),
              AppSectionItem(
                title: context.tr(LocaleKeys.checkout_addNewAddress),
                prefixIcon: Icons.add,
                trailingWidget: const SizedBox(),
                onTap: () => _showAddEditDialog(context),
              ),
            ],
          ),
          orElse: () => AppSectionWithHeader(
            sectionName: context.tr(LocaleKeys.checkout_shippingAddress),
            children: [
              AppSectionItem(
                title: context.tr(LocaleKeys.checkout_addNewAddress),
                prefixIcon: Icons.add,
                trailingWidget: SizedBox(),
                onTap: () => _showAddEditDialog(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSuccess(BuildContext context, String localeKey) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.tr(localeKey))));
  }
}
