import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/core/helpers/extensions.dart';
import 'package:labees_dashboard/core/helpers/phone_number_helper.dart';
import 'package:labees_dashboard/core/localization/locale_keys.g.dart';
import 'package:labees_dashboard/core/network/models/brand_contact_model.dart';
import 'package:labees_dashboard/core/network/models/brand_location_model.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';
import 'package:labees_dashboard/core/network/models/social_link_model.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/features/users/data/models/brand_create_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/create_user_request_model.dart';
import 'package:labees_dashboard/features/users/data/models/vendor_create_request_model.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_cubit.dart';
import 'package:labees_dashboard/features/users/presentation/cubits/users_state.dart';
import 'package:labees_dashboard/features/users/presentation/screens/users_management_screen.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_admin_form.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_customer_form.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_form_widgets.dart';
import 'package:labees_dashboard/features/users/presentation/widgets/add_new_user_vendor_form.dart';
import 'package:labees_dashboard/features/vendor_invitations/presentation/vendor_invitations_screen.dart';
import 'package:go_router/go_router.dart';

class AddNewUserScreen extends StatefulWidget {
  const AddNewUserScreen({super.key});

  static const String routePath = '/admin/add-new-user';

  @override
  State<AddNewUserScreen> createState() => _AddNewUserScreenState();
}

class _AddNewUserScreenState extends State<AddNewUserScreen> {
  int _selectedUserTypeIndex = -1;

  final GlobalKey<FormState> _vendorFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _customerFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _adminFormKey = GlobalKey<FormState>();

  final TextEditingController _vendorFullNameController =
      TextEditingController();
  final TextEditingController _vendorEmailController = TextEditingController();
  final TextEditingController _vendorPhoneController = TextEditingController();
  final TextEditingController _vendorDobController = TextEditingController();
  Gender? _vendorGender;
  Gender? _customerGender;
  CommissionPlan? _vendorPlan = CommissionPlan.tier0;

  final List<TextEditingController> _vendorControllers = List.generate(
    15,
    (index) => TextEditingController(),
  );

  final List<TextEditingController> _customerControllers = List.generate(
    7,
    (index) => TextEditingController(),
  );

  bool _showBrandRetry = false;
  List<String> _selectedCategoryIds = [];

  final ImagePicker _imagePicker = ImagePicker();
  XFile? _vendorLogoFile;

  /// FR-031: picks a logo; on failure shows an error and keeps the previous one.
  Future<void> _pickVendorLogo() async {
    try {
      final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      if (!mounted) return;
      setState(() => _vendorLogoFile = picked);
    } catch (_) {
      if (!mounted) return;
      AppNotifications.showError(context, 'add_user.logo_pick_error'.tr());
    }
  }

  @override
  void dispose() {
    _vendorFullNameController.dispose();
    _vendorEmailController.dispose();
    _vendorPhoneController.dispose();
    _vendorDobController.dispose();
    for (final c in _vendorControllers) {
      c.dispose();
    }
    for (final c in _customerControllers) {
      c.dispose();
    }
    super.dispose();
  }

  /// Customer (1) and Admin (2) forms share [_customerControllers]; clear them
  /// (and the gender) when switching between the two so stale input never carries over.
  void _selectSharedForm(int index) {
    setState(() {
      if (_selectedUserTypeIndex != index) {
        for (final c in _customerControllers) {
          c.clear();
        }
        _customerGender = null;
      }
      _selectedUserTypeIndex = index;
    });
  }

  void _onVendorSubmit() {
    if (!(_vendorFormKey.currentState?.validate() ?? false)) return;
    final vendorRequest = VendorCreateRequestModel(
      fullName: _vendorFullNameController.text.trim(),
      email: _vendorEmailController.text.trim(),
      password: _vendorControllers[9].text,
      confirmPassword: _vendorControllers[9].text,
      phoneNumber: PhoneHelper.withQatarCode(_vendorPhoneController.text),
      gender: _vendorGender ?? Gender.male,
      dob: _vendorDobController.text.trim(),
    );
    final storeName = _vendorControllers[2].text.trim();
    final storeNameAr = _vendorControllers[12].text.trim();
    final storeDescription = _vendorControllers[3].text.trim();
    final storeDescriptionAr = _vendorControllers[13].text.trim();

    // Map the section-04 (Contact & Location) fields into the contract models;
    // empty sub-fields are omitted so we never send blank values.
    final phone = _vendorControllers[5].text.trim();
    final email = _vendorControllers[4].text.trim();
    final whatsapp = _vendorControllers[11].text.trim();
    final address = _vendorControllers[6].text.trim();
    final socialUrl = _vendorControllers[1].text.trim();

    final contact = (phone.isEmpty && email.isEmpty && whatsapp.isEmpty)
        ? null
        : BrandContact(
            phone: phone.isEmpty ? null : PhoneHelper.withQatarCode(phone),
            email: email.isEmpty ? null : email,
            whatsapp: whatsapp.isEmpty ? null : whatsapp,
          );
    final location = address.isEmpty ? null : BrandLocation(address: address);
    final socialLinks = socialUrl.isEmpty
        ? null
        : [
            SocialLink(
              platform: socialPlatformFromUrl(socialUrl),
              url: socialUrl,
            ),
          ];

    final brandRequest = BrandCreateRequestModel(
      name: BrandName(
        en: BrandNameLocale(name: storeName, description: storeName),
        ar: BrandNameLocale(name: storeNameAr, description: storeNameAr),
      ),
      description: BrandName(
        en: BrandNameLocale(
          name: storeDescription,
          description: storeDescription,
        ),
        ar: BrandNameLocale(
          name: storeDescriptionAr,
          description: storeDescriptionAr,
        ),
      ),
      categoryIds: _selectedCategoryIds,
      contact: contact,
      location: location,
      socialLinks: socialLinks,
      // Required; the dropdown's validator guarantees non-null before submit.
      commissionPlan: _vendorPlan!,
      // Placeholder — the real owner id is unknown here; UsersCubit overwrites
      // it with the id returned from creating the brand owner (step 1).
      ownerId: '',
    );
    context.read<UsersCubit>().createVendorWithBrand(
      vendorRequest: vendorRequest,
      brandRequest: brandRequest,
      logoFile: _vendorLogoFile,
    );
  }

  void _onCustomerSubmit() {
    if (!(_customerFormKey.currentState?.validate() ?? false)) return;
    context.read<UsersCubit>().createUser(
      CreateUserRequestModel(
        fullName: _customerControllers[0].text.trim(),
        email: _customerControllers[1].text.trim(),
        phoneNumber: _customerControllers[2].text.trim(),
        gender: _customerGender,
        dob: _customerControllers[5].text.trim().isNotEmpty
            ? _customerControllers[5].text.trim()
            : null,
        password: _customerControllers[4].text,
        confirmPassword: _customerControllers[4].text,
        role: UserRole.customer,
      ),
    );
  }

  void _onAdminSubmit() {
    if (!(_adminFormKey.currentState?.validate() ?? false)) return;
    context.read<UsersCubit>().createUser(
      CreateUserRequestModel(
        fullName: _customerControllers[0].text.trim(),
        email: _customerControllers[1].text.trim(),
        phoneNumber: _customerControllers[2].text.trim(),
        password: _customerControllers[3].text,
        confirmPassword: _customerControllers[3].text,
        gender: Gender.male,
        dob: "1990-01-22",
        role: UserRole.admin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsersCubit, UsersState>(
      listenWhen: (_, curr) => curr.maybeWhen(
        createVendorWithBrandSuccess: () => true,
        createVendorError: (_) => true,
        createBrandError: (_) => true,
        createUserSuccess: () => true,
        createUserError: (_) => true,
        orElse: () => false,
      ),
      listener: (context, state) {
        state.whenOrNull(
          createVendorWithBrandSuccess: () {
            AppNotifications.showSuccess(
              context,
              LocaleKeys.add_user_create_success.tr(),
            );
            context.go(UsersManagementScreen.routePath);
          },
          createVendorError: (message) =>
              AppNotifications.showError(context, message),
          createBrandError: (message) {
            AppNotifications.showError(context, message);
            setState(() => _showBrandRetry = true);
          },
          createUserSuccess: () {
            final isCustomer = _selectedUserTypeIndex == 1;
            AppNotifications.showSuccess(
              context,
              isCustomer
                  ? 'add_user.create_customer_success'.tr()
                  : 'add_user.create_admin_success'.tr(),
            );
            context.go(UsersManagementScreen.routePath);
          },
          createUserError: (message) =>
              AppNotifications.showError(context, message),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 32.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Gap(32.h),
              _buildUserTypeSelection(),
              if (_selectedUserTypeIndex != -1) Gap(40.h),
              if (_selectedUserTypeIndex == 0) ...[
                _buildVendorInvitationChoice(),
                Gap(20.h),
                AddNewUserVendorForm(
                  formKey: _vendorFormKey,
                  fullNameController: _vendorFullNameController,
                  emailController: _vendorEmailController,
                  phoneController: _vendorPhoneController,
                  dobController: _vendorDobController,
                  selectedGender: _vendorGender,
                  onGenderChanged: (val) => setState(
                    () => _vendorGender = val == 'Female'
                        ? Gender.female
                        : Gender.male,
                  ),
                  selectedPlan: _vendorPlan,
                  onPlanChanged: (plan) => setState(() => _vendorPlan = plan),
                  vendorControllers: _vendorControllers,
                  passwordController: _vendorControllers[9],
                  onCategoryIdsChanged: (ids) {
                    _selectedCategoryIds = ids;
                  },
                  showBrandRetry: _showBrandRetry,
                  onBrandRetry: () {
                    setState(() => _showBrandRetry = false);
                    context.read<UsersCubit>().retryBrandCreation();
                  },
                  logoFile: _vendorLogoFile,
                  onPickLogo: _pickVendorLogo,
                  onSubmit: _onVendorSubmit,
                  onCancel: () => setState(() => _selectedUserTypeIndex = -1),
                ),
              ],
              if (_selectedUserTypeIndex == 1)
                AddNewUserCustomerForm(
                  formKey: _customerFormKey,
                  customerControllers: _customerControllers,
                  selectedGender: _customerGender,
                  onGenderChanged: (gender) =>
                      setState(() => _customerGender = gender),
                  onSubmit: _onCustomerSubmit,
                  onCancel: () => setState(() => _selectedUserTypeIndex = -1),
                ),
              if (_selectedUserTypeIndex == 2)
                AddNewUserAdminForm(
                  formKey: _adminFormKey,
                  customerControllers: _customerControllers,
                  onSubmit: _onAdminSubmit,
                  onCancel: () => setState(() => _selectedUserTypeIndex = -1),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(20.r),
          child: Container(
            padding: EdgeInsets.all(8.w),
            child: Icon(
              Icons.arrow_back,
              color: AppColors.mainDarkBlueColor,
              size: 24.sp,
            ),
          ),
        ),
        Gap(8.w),
        Text(
          'Add New User',
          style: TextStyle(
            fontFamily: FontFamilyHelper.changa,
            fontSize: 25.sp,
            fontWeight: FontWeightHelper.bold,
            color: AppColors.mainDarkBlueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildVendorInvitationChoice() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.mainDarkBlueColor.withValues(alpha: 0.06),
        border: Border.all(
          color: AppColors.mainDarkBlueColor.withValues(alpha: 0.25),
        ),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.phone_android_outlined,
            color: AppColors.mainDarkBlueColor,
            size: 28.sp,
          ),
          Gap(14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recommended: Invite vendor by SMS',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                Text(
                  'The vendor verifies their Qatar phone, confirms the required email, and creates their own password.',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 13.sp,
                    color: AppColors.greyBlueColor,
                  ),
                ),
              ],
            ),
          ),
          Gap(16.w),
          FilledButton.icon(
            onPressed: () => context.push(VendorInvitationsScreen.routePath),
            icon: const Icon(Icons.send_to_mobile_outlined),
            label: const Text('Open Vendor Invitations'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.mainDarkBlueColor,
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserTypeSelection() {
    return Row(
      spacing: 16.w,
      children: [
        AddNewUserTypeCard(
          icon: Icons.store_outlined,
          title: 'Vendor',
          description:
              'Create an account for a business partner to sell products.',
          isSelected: _selectedUserTypeIndex == 0,
          onTap: () {
            setState(() => _selectedUserTypeIndex = 0);
            final alreadyLoaded = context.read<UsersCubit>().state.maybeWhen(
              loadMainCategoriesSuccess: (_) => true,
              orElse: () => false,
            );
            if (!alreadyLoaded) {
              context.read<UsersCubit>().loadMainCategories();
            }
          },
        ),
        AddNewUserTypeCard(
          icon: Icons.person_outline,
          title: 'Customer',
          description: 'Create an account for an end-user to purchase items.',
          isSelected: _selectedUserTypeIndex == 1,
          onTap: () => _selectSharedForm(1),
        ),
        AddNewUserTypeCard(
          icon: Icons.security_outlined,
          title: 'Admin User',
          description:
              'Create an internal account for platform management and oversight',
          isSelected: _selectedUserTypeIndex == 2,
          onTap: () => _selectSharedForm(2),
        ),
      ],
    );
  }
}
