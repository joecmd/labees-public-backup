import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/helpers/app_dialogs.dart';
import '../../../../core/localization/locale_keys.g.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/styles.dart';
import '../../../../core/widgets/app_text_button.dart';
import '../../../../core/widgets/labees_app_bar.dart';
import '../../../checkout/presentation/widgets/add_edit_address_dialog.dart';
import '../../data/models/address_model.dart';
import '../cubits/addresses_cubit.dart';
import '../cubits/addresses_state.dart';

@RoutePage()
class SavedAddressesScreen extends StatelessWidget implements AutoRouteWrapper {
  const SavedAddressesScreen({super.key});

  static const String path = '/saved-addresses';

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AddressesCubit>()..fetchAddresses(),
      child: this,
    );
  }

  static String? _clean(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) return null;
    const placeholders = {'n/a', 'na', 'null', 'undefined', '-', '—', '.'};
    return placeholders.contains(normalized.toLowerCase()) ? null : normalized;
  }

  Future<void> _showAddressDialog(
    BuildContext context, {
    AddressModel? address,
  }) async {
    final cubit = context.read<AddressesCubit>();
    final succeeded = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEditAddressDialog(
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

  Future<void> _confirmDelete(BuildContext context, String addressId) async {
    final cubit = context.read<AddressesCubit>();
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
            child: Text(context.tr(LocaleKeys.common_cancel)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              context.tr(LocaleKeys.checkout_delete),
              style: TextStyle(color: AppColors.redColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final succeeded = await cubit.deleteAddress(addressId);
    if (succeeded && context.mounted) {
      _showSuccess(context, LocaleKeys.checkout_addressDeletedSuccessfully);
    }
  }

  void _showSuccess(BuildContext context, String localeKey) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.tr(localeKey))));
  }

  Widget _addressTile(BuildContext context, AddressModel address) {
    final label =
        _clean(address.label) ??
        context.tr(LocaleKeys.checkout_addressFallback);
    final details = <String>[
      ?_clean(address.buildingNumber),
      ?_clean(address.floor),
      ?_clean(address.directions),
      ?_clean(address.area),
      ?_clean(address.street),
      ?_clean(address.city),
    ];
    final addressId = address.id;

    return Card(
      color: AppColors.whiteColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: AppColors.offWhiteColor, width: 1.5),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
        child: ListTile(
          leading: Icon(
            Icons.location_on_outlined,
            color: AppColors.mainDarkBlueColor,
          ),
          title: Row(
            children: [
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.cairo16DarkBlueRegular,
                ),
              ),
              if (address.isDefault == true) ...[
                SizedBox(width: 6.w),
                Tooltip(
                  message: context.tr(LocaleKeys.checkout_setAsDefault),
                  child: Icon(
                    Icons.check_circle,
                    size: 18.sp,
                    color: AppColors.tealColor,
                  ),
                ),
              ],
            ],
          ),
          subtitle: details.isEmpty
              ? null
              : Text(
                  details.join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.cairo14greyBlueRegular,
                ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: context.tr(LocaleKeys.checkout_editAddress),
                icon: Icon(Icons.edit_outlined, size: 20.sp),
                onPressed: () => _showAddressDialog(context, address: address),
              ),
              IconButton(
                tooltip: context.tr(LocaleKeys.checkout_deleteAddress),
                icon: Icon(
                  Icons.delete_outline,
                  size: 20.sp,
                  color: AppColors.redColor,
                ),
                onPressed: addressId == null
                    ? null
                    : () => _confirmDelete(context, addressId),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, AddressesState state) {
    return state.maybeWhen(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.mainDarkBlueColor),
      ),
      loadError: (message) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 42.sp,
              color: AppColors.greyBlueColor,
            ),
            SizedBox(height: 12.h),
            Text(
              context.tr(message),
              textAlign: TextAlign.center,
              style: TextStyles.cairo15DarkBlueRegular,
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: 140.w,
              child: AppTextButton(
                text: context.tr(LocaleKeys.common_retry),
                textStyle: TextStyles.cairo15WhiteRegular,
                onPressed: () =>
                    context.read<AddressesCubit>().fetchAddresses(),
              ),
            ),
          ],
        ),
      ),
      loaded: (addresses) {
        if (addresses.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_off_outlined,
                  size: 52.sp,
                  color: AppColors.greyBlueColor,
                ),
                SizedBox(height: 12.h),
                Text(
                  context.tr(LocaleKeys.profile_noSavedAddresses),
                  textAlign: TextAlign.center,
                  style: TextStyles.cairo16DarkBlueRegular,
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          itemCount: addresses.length,
          separatorBuilder: (_, _) => SizedBox(height: 8.h),
          itemBuilder: (_, index) => _addressTile(context, addresses[index]),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddressesCubit, AddressesState>(
      buildWhen: (previous, current) =>
          current is AddressesLoading ||
          current is AddressesLoaded ||
          current is AddressesLoadError,
      listenWhen: (previous, current) => current is AddressMutationFailed,
      listener: (context, state) {
        state.whenOrNull(
          mutationFailed: (message) =>
              AppDialogs.showDialogError(context, context.tr(message)),
        );
      },
      builder: (context, state) => Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                LabeesAppBar(
                  title: context.tr(LocaleKeys.profile_savedAddresses),
                ),
                Expanded(child: _buildContent(context, state)),
                SizedBox(height: 12.h),
                AppTextButton(
                  text: context.tr(LocaleKeys.checkout_addNewAddress),
                  textStyle: TextStyles.cairo15WhiteRegular,
                  onPressed: () => _showAddressDialog(context),
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
