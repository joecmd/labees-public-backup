import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/shared_pref_helper.dart';
import '../../../../core/localization/locale_keys.g.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/styles.dart';
import '../../../../core/widgets/app_text_button.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../../../addresses/data/models/address_model.dart';
import '../../../addresses/data/models/coordinates_model.dart';
import '../../../addresses/data/models/create_address_request_model.dart';
import '../../../addresses/data/models/update_address_request_model.dart';
import '../../../addresses/presentation/screens/location_picker_screen.dart';

typedef CreateAddressCallback =
    Future<bool> Function(CreateAddressRequestModel request);
typedef UpdateAddressCallback =
    Future<bool> Function(String addressId, UpdateAddressRequestModel request);

class AddEditAddressDialog extends StatefulWidget {
  const AddEditAddressDialog({
    super.key,
    this.address,
    required this.onCreate,
    required this.onUpdate,
  });

  final AddressModel? address;
  final CreateAddressCallback onCreate;
  final UpdateAddressCallback onUpdate;

  @override
  State<AddEditAddressDialog> createState() => _AddEditAddressDialogState();
}

class _AddEditAddressDialogState extends State<AddEditAddressDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  late final TextEditingController _buildingNumberController;
  late final TextEditingController _floorController;
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _directionsController;

  CoordinatesModel? _coordinates;
  String? _locationName;
  late String _propertyType;
  late bool _isDefault;
  late final String _initialLabel;
  late final String _initialBuildingNumber;
  late final String _initialFloor;
  late final String _initialFullName;
  late final String _initialPhone;
  late final String _initialDirections;
  late final String? _initialLocationName;
  late final String _initialPropertyType;
  late final bool _initialIsDefault;
  bool _isChanged = false;
  bool _isSubmitting = false;
  bool _showLocationError = false;

  bool get isEditMode => widget.address != null;

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    final phone = isEditMode
        ? (address?.phone ?? '')
        : SharedPrefHelper.user.phoneNumber;

    _labelController = TextEditingController(text: address?.label ?? '');
    _buildingNumberController = TextEditingController(
      text: address?.buildingNumber ?? '',
    );
    _floorController = TextEditingController(text: address?.floor ?? '');
    _fullNameController = TextEditingController(
      // Mirror the phone rule: in edit mode keep the address's own stored name
      // (empty when null) — never fall back to the account name, or a null
      // stored name would silently overwrite the contact with the account's on
      // save. Only pre-fill from the account when adding a brand-new address.
      text: isEditMode
          ? (address?.fullName ?? '')
          : SharedPrefHelper.user.fullName,
    );
    _phoneController = TextEditingController(text: phone);
    _directionsController = TextEditingController(
      text: address?.directions ?? '',
    );
    _coordinates = address?.coordinates;
    _locationName = address?.street;
    _propertyType = address?.propertyType ?? 'house';
    _isDefault = address?.isDefault ?? false;

    _initialLabel = _labelController.text;
    _initialBuildingNumber = _buildingNumberController.text;
    _initialFloor = _floorController.text;
    _initialFullName = _fullNameController.text;
    _initialPhone = _phoneController.text;
    _initialDirections = _directionsController.text;
    _initialLocationName = _locationName;
    _initialPropertyType = _propertyType;
    _initialIsDefault = _isDefault;

    for (final controller in _controllers) {
      controller.addListener(_checkChanged);
    }
  }

  List<TextEditingController> get _controllers => [
    _labelController,
    _buildingNumberController,
    _floorController,
    _fullNameController,
    _phoneController,
    _directionsController,
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.removeListener(_checkChanged);
      controller.dispose();
    }
    super.dispose();
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return context.tr(LocaleKeys.checkout_fieldRequired);
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final requiredError = _validateRequired(value);
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 8) {
      return context.tr(LocaleKeys.auth_phoneErrorMessage);
    }
    return null;
  }

  String? _optionalText(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _pickOnMap() async {
    final result = await context.router.push<LocationPickerResult>(
      LocationPickerRoute(
        initialLat: _coordinates?.lat,
        initialLng: _coordinates?.lng,
      ),
    );
    if (result == null || !mounted) return;

    setState(() {
      _coordinates = CoordinatesModel(
        lat: result.coordinates.latitude,
        lng: result.coordinates.longitude,
      );
      _locationName = result.displayName;
      _showLocationError = false;
    });
    _checkChanged();
  }

  Future<void> _handleSubmit() async {
    if (_coordinates == null) {
      setState(() => _showLocationError = true);
    }
    if (!(_formKey.currentState?.validate() ?? false) ||
        _coordinates == null ||
        (isEditMode && !_isChanged)) {
      return;
    }

    setState(() => _isSubmitting = true);
    var succeeded = false;
    try {
      if (isEditMode) {
        final addressId = widget.address?.id;
        if (addressId == null) return;

        succeeded = await widget.onUpdate(
          addressId,
          UpdateAddressRequestModel(
            // Explicit null clears these visible optional fields. Hidden legacy
            // fields are omitted and therefore preserved by the backend.
            buildingNumber: _optionalText(_buildingNumberController),
            floor: _optionalText(_floorController),
            directions: _optionalText(_directionsController),
            isDefault: _isDefault,
            coordinates: _coordinates,
            street: _locationName,
            propertyType: _propertyType,
            label: _labelController.text.trim(),
            fullName: _fullNameController.text.trim(),
            phone: _phoneController.text.trim(),
          ),
        );
      } else {
        succeeded = await widget.onCreate(
          CreateAddressRequestModel(
            buildingNumber: _optionalText(_buildingNumberController),
            floor: _optionalText(_floorController),
            directions: _optionalText(_directionsController),
            isDefault: _isDefault,
            coordinates: _coordinates!,
            street: _locationName,
            propertyType: _propertyType,
            label: _labelController.text.trim(),
            fullName: _fullNameController.text.trim(),
            phone: _phoneController.text.trim(),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr(LocaleKeys.common_loading_error))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }

    if (succeeded && mounted) Navigator.pop(context, true);
  }

  void _checkChanged() {
    final address = widget.address;
    final changed =
        _labelController.text.trim() != _initialLabel.trim() ||
        _buildingNumberController.text.trim() !=
            _initialBuildingNumber.trim() ||
        _floorController.text.trim() != _initialFloor.trim() ||
        _fullNameController.text.trim() != _initialFullName.trim() ||
        _phoneController.text.trim() != _initialPhone.trim() ||
        _directionsController.text.trim() != _initialDirections.trim() ||
        _locationName != _initialLocationName ||
        _propertyType != _initialPropertyType ||
        _coordinates?.lat != address?.coordinates?.lat ||
        _coordinates?.lng != address?.coordinates?.lng ||
        _isDefault != _initialIsDefault;

    if (changed != _isChanged && mounted) {
      setState(() => _isChanged = changed);
    }
  }

  Widget _fieldLabel(String text) => Padding(
    padding: EdgeInsets.only(bottom: 6.h),
    child: Text(text, style: TextStyles.cairo14greyBlueRegular),
  );

  Widget _sectionHeading(String title, {String? subtitle}) => Padding(
    padding: EdgeInsets.only(top: 18.h, bottom: 10.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyles.cairo18DarkBlueSemiBold.copyWith(fontSize: 17.sp),
        ),
        if (subtitle != null) ...[
          SizedBox(height: 2.h),
          Text(subtitle, style: TextStyles.cairo14greyBlueRegular),
        ],
      ],
    ),
  );

  String _propertyTypeLabel(String value) => switch (value) {
    'villa' => context.tr(LocaleKeys.checkout_propertyVilla),
    'apartment' => context.tr(LocaleKeys.checkout_propertyApartment),
    'office' => context.tr(LocaleKeys.checkout_propertyOffice),
    _ => context.tr(LocaleKeys.checkout_propertyHouse),
  };

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: Dialog(
        backgroundColor: AppColors.whiteColor,
        insetPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 24.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560.w,
            maxHeight: MediaQuery.sizeOf(context).height * 0.92,
          ),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditMode
                          ? context.tr(LocaleKeys.checkout_editAddress)
                          : context.tr(LocaleKeys.checkout_addNewAddress),
                      style: TextStyles.cairo18DarkBlueSemiBold,
                    ),
                    SizedBox(height: 8.h),
                    if (_showLocationError)
                      Container(
                        width: double.infinity,
                        margin: EdgeInsets.only(bottom: 16.h),
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.redColor.withAlpha(25),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: AppColors.redColor.withAlpha(120),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: AppColors.redColor,
                              size: 20.sp,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                context.tr(
                                  LocaleKeys.checkout_pickLocationError,
                                ),
                                style: TextStyles.cairo14greyBlueRegular
                                    .copyWith(color: AppColors.redColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    InkWell(
                      borderRadius: BorderRadius.circular(14.r),
                      onTap: _isSubmitting ? null : _pickOnMap,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: AppColors.offWhiteColor,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: _showLocationError
                                ? AppColors.redColor
                                : AppColors.offWhiteColor,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: AppColors.mainDarkBlueColor,
                              size: 28.r,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr(LocaleKeys.checkout_address),
                                    style: TextStyles.cairo14greyBlueRegular,
                                  ),
                                  Text(
                                    _locationName ??
                                        context.tr(
                                          LocaleKeys.checkout_pickLocation,
                                        ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyles.cairo15DarkBlueRegular,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                    ),
                    _sectionHeading(
                      context.tr(LocaleKeys.checkout_locationType),
                      subtitle: context.tr(
                        LocaleKeys.checkout_locationTypeHint,
                      ),
                    ),
                    _fieldLabel(context.tr(LocaleKeys.checkout_addressName)),
                    AppTextFormField(
                      controller: _labelController,
                      hintText: context.tr(LocaleKeys.checkout_addressNameHint),
                      validator: _validateRequired,
                    ),
                    SizedBox(height: 16.h),
                    DropdownButtonFormField<String>(
                      initialValue: _propertyType,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.offWhiteColor,
                        prefixIcon: const Icon(Icons.home_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: const ['house', 'villa', 'apartment', 'office']
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(_propertyTypeLabel(type)),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: _isSubmitting
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() => _propertyType = value);
                              _checkChanged();
                            },
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextFormField(
                            controller: _buildingNumberController,
                            hintText: context.tr(
                              LocaleKeys.checkout_buildingNumber,
                            ),
                            validator: (_) => null,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: AppTextFormField(
                            controller: _floorController,
                            hintText: context.tr(LocaleKeys.checkout_doorFloor),
                            validator: (_) => null,
                          ),
                        ),
                      ],
                    ),
                    _sectionHeading(
                      context.tr(LocaleKeys.checkout_recipientDetails),
                      subtitle: context.tr(
                        LocaleKeys.checkout_recipientDetailsHint,
                      ),
                    ),
                    _fieldLabel(context.tr(LocaleKeys.checkout_recipientName)),
                    AppTextFormField(
                      controller: _fullNameController,
                      hintText: context.tr(LocaleKeys.checkout_recipientName),
                      validator: _validateRequired,
                    ),
                    SizedBox(height: 14.h),
                    _fieldLabel(context.tr(LocaleKeys.checkout_phoneNumber)),
                    AppTextFormField(
                      controller: _phoneController,
                      hintText: context.tr(LocaleKeys.checkout_phoneNumber),
                      keyboardType: TextInputType.phone,
                      validator: _validatePhone,
                    ),
                    _sectionHeading(
                      context.tr(LocaleKeys.checkout_deliveryPreferences),
                      subtitle: context.tr(
                        LocaleKeys.checkout_deliveryPreferencesHint,
                      ),
                    ),
                    AppTextFormField(
                      controller: _directionsController,
                      hintText: context.tr(
                        LocaleKeys.checkout_deliveryInstructionsHint,
                      ),
                      maxLines: 3,
                      validator: (_) => null,
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Checkbox(
                          value: _isDefault,
                          onChanged: _isSubmitting
                              ? null
                              : (value) {
                                  setState(() {
                                    _isDefault = value ?? false;
                                  });
                                  _checkChanged();
                                },
                          activeColor: AppColors.mainDarkBlueColor,
                        ),
                        Expanded(
                          child: Text(
                            context.tr(LocaleKeys.checkout_setAsDefault),
                            style: TextStyles.cairo15DarkBlueRegular,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextButton(
                            text: context.tr(LocaleKeys.common_cancel),
                            backgroundColor: AppColors.greyColor,
                            textStyle: TextStyles.cairo15WhiteRegular,
                            onPressed: _isSubmitting
                                ? null
                                : () => Navigator.pop(context),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: AppTextButton(
                            text: isEditMode
                                ? context.tr(LocaleKeys.common_update)
                                : context.tr(LocaleKeys.common_add),
                            backgroundColor: AppColors.mainDarkBlueColor,
                            textStyle: TextStyles.cairo15WhiteRegular,
                            onPressed:
                                (_isSubmitting || (isEditMode && !_isChanged))
                                ? null
                                : _handleSubmit,
                            child: _isSubmitting
                                ? SizedBox(
                                    width: 22.r,
                                    height: 22.r,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.whiteColor,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
