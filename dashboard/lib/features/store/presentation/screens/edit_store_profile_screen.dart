import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:labees_dashboard/core/helpers/app_dialogs.dart';
import 'package:labees_dashboard/core/helpers/extensions.dart';
import 'package:labees_dashboard/core/helpers/image_url_helper.dart';
import 'package:labees_dashboard/core/localization/locale_keys.g.dart';
import 'package:labees_dashboard/core/network/api_error_handler.dart';
import 'package:labees_dashboard/core/themes/app_colors.dart';
import 'package:labees_dashboard/core/themes/font_helper.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/categories/data/models/category_model.dart';
import 'package:labees_dashboard/features/products/presentation/screens/manage_products_screen.dart';
import 'package:labees_dashboard/features/store/presentation/cubits/store_cubit.dart';
import 'package:labees_dashboard/features/store/presentation/screens/store_profile_screen.dart';
import 'package:labees_dashboard/features/store/presentation/cubits/store_state.dart';
import 'package:labees_dashboard/features/store/presentation/widgets/edit_store_profile_sections.dart';
import 'package:labees_dashboard/features/store/presentation/widgets/vendor_notifications_section.dart';

class EditStoreProfileScreen extends StatelessWidget {
  const EditStoreProfileScreen({super.key, this.managedBrandId});

  final String? managedBrandId;

  static const String routePath = '/vendor/edit-store-profile';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StoreCubit>(
      create: (_) {
        final cubit = GetIt.instance<StoreCubit>();
        if (managedBrandId != null) cubit.manageBrand(managedBrandId!);
        return cubit;
      },
      child: const _EditStoreProfileView(),
    );
  }
}

class _EditStoreProfileView extends StatefulWidget {
  const _EditStoreProfileView();

  @override
  State<_EditStoreProfileView> createState() => _EditStoreProfileViewState();
}

class _EditStoreProfileViewState extends State<_EditStoreProfileView> {
  List<CategoryModel> _platformCategories = [];
  String? _displayLogoUrl;
  String? _displayCoverUrl;

  /// Locally-picked logo, previewed immediately but only uploaded on Save.
  XFile? _pickedLogo;

  /// Locally-picked banner/cover, previewed immediately but only uploaded on Save.
  XFile? _pickedCover;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<StoreCubit>();
    cubit.loadStoreProfile();
    cubit.loadCategories();
    cubit.loadPlatformMainCategories();
  }

  /// FR-047: pick a logo and preview it locally. The upload is deferred to the
  /// "Save All Changes" action (see StoreCubit.updateBrand) so a picked-but-unsaved
  /// image is never orphaned on the backend. A picker failure is handled here.
  Future<void> _onChangeLogo() async {
    try {
      final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      if (!mounted) return;
      context.read<StoreCubit>().stageLogo(picked);
      setState(() => _pickedLogo = picked);
    } catch (_) {
      if (!mounted) return;
      AppNotifications.showError(
        context,
        LocaleKeys.store_upload_logo_error.tr(),
      );
    }
  }

  /// Pick a banner/cover and preview it locally; uploaded on Save (mirrors logo).
  Future<void> _onChangeCover() async {
    try {
      final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      if (!mounted) return;
      context.read<StoreCubit>().stageCover(picked);
      setState(() => _pickedCover = picked);
    } catch (_) {
      if (!mounted) return;
      AppNotifications.showError(
        context,
        LocaleKeys.store_upload_logo_error.tr(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreCubit>();

    return MultiBlocListener(
      listeners: [
        BlocListener<StoreCubit, StoreState>(
          listenWhen: (_, current) =>
              current is StoreProfileSuccess || current is StoreProfileError,
          listener: (context, state) {
            state.whenOrNull(
              profileSuccess: (brand) {
                setState(() {
                  _displayLogoUrl = ImageHelper.getNullableImageUrl(
                    brand.effectiveImageUrl,
                  );
                  _displayCoverUrl = ImageHelper.getNullableImageUrl(
                    brand.coverUrl,
                  );
                });
              },
            );
          },
        ),
        BlocListener<StoreCubit, StoreState>(
          listenWhen: (_, current) =>
              current is StoreUpdateSuccess || current is StoreUpdateError,
          listener: (context, state) {
            state.whenOrNull(
              updateSuccess: () => AppNotifications.showSuccess(
                context,
                LocaleKeys.store_update_success.tr(),
              ),
              updateError: (message, statusCode) {
                final resolved = message.isNotEmpty
                    ? message
                    : LocaleKeys.store_update_error.tr();
                // FR-019: a 422 (e.g. removing a category that still has
                // products) is surfaced via the Pattern 2 dialog; the user's
                // edits remain on screen (controllers untouched).
                if (statusCode == ResponseCode.apiLogicError) {
                  AppDialogs.showDialogError(context, resolved);
                } else {
                  AppNotifications.showError(context, resolved);
                }
              },
            );
          },
        ),
        // Platform main categories for the Store Sections checkbox list
        BlocListener<StoreCubit, StoreState>(
          listenWhen: (_, current) =>
              current is StorePlatformCategoriesSuccess ||
              current is StorePlatformCategoriesError,
          listener: (context, state) {
            state.whenOrNull(
              platformCategoriesSuccess: (cats) {
                setState(() => _platformCategories = cats);
              },
            );
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.offWhiteColor,
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 28.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Gap(33.h),
                Text(
                  'Edit Store Profile',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.changa,
                    fontSize: 40.sp,
                    fontWeight: FontWeightHelper.bold,
                    color: AppColors.mainDarkBlueColor,
                  ),
                ),
                Text(
                  'Manage your store\'s public details and visual identity',
                  style: TextStyle(
                    fontFamily: FontFamilyHelper.cairo,
                    fontSize: 16.sp,
                    fontWeight: FontWeightHelper.medium,
                    color: AppColors.greyBlueColor,
                  ),
                ),
                Gap(60.h),

                // ── Visual Identity ──────────────────────────────────
                VisualIdentitySection(
                  imageUrl: _displayLogoUrl,
                  pickedFile: _pickedLogo,
                  onChangeLogo: _onChangeLogo,
                ),
                Gap(40.h),

                // ── Store Banner ─────────────────────────────────────
                StoreBannerSection(
                  coverUrl: _displayCoverUrl,
                  pickedFile: _pickedCover,
                  onChangeCover: _onChangeCover,
                ),
                Gap(40.h),

                // ── Basic Store Information ───────────────────────────
                BasicStoreInfoSection(
                  enNameController: cubit.enNameController,
                  arNameController: cubit.arNameController,
                  enDescriptionController: cubit.enDescriptionController,
                  arDescriptionController: cubit.arDescriptionController,
                ),
                Gap(40.h),

                // TODO(#006): Assigned categories section hidden — no dedicated
                // API for standalone category assignment from edit profile; sections
                // are managed via the Store Sections checkboxes below.
                // CategoryAssignmentSection(
                //   categories: _categories.map((c) => CategoryItem(c.id, c.content ?? c.slug ?? c.id)).toList(),
                //   selectedIds: cubit.selectedCategoryIds.toList(),
                //   onToggle: cubit.toggleCategory,
                // ),
                // Gap(40.h),

                // ── Contact & Location ───────────────────────────────
                ContactAndLocationSection(
                  phoneController: cubit.phoneController,
                  emailController: cubit.emailController,
                  addressController: cubit.addressController,
                  socialUrlController: cubit.socialUrlController,
                  whatsappController: cubit.whatsappController,
                ),
                Gap(40.h),

                // ── Pickup Location (map pin → ShipBee fromAddress) ───
                PickupLocationSection(
                  initial: (cubit.pickupLat != null && cubit.pickupLng != null)
                      ? LatLng(cubit.pickupLat!, cubit.pickupLng!)
                      : null,
                  initialAddress: cubit.pickupAddress,
                  onSearch: cubit.searchPlaces,
                  onReverseGeocode: cubit.reverseGeocode,
                  onConfirmed: (lat, lng, address) {
                    cubit.pickupLat = lat;
                    cubit.pickupLng = lng;
                    cubit.pickupAddress = address;
                  },
                ),
                Gap(40.h),

                // ── Store Sections (main-category checkbox list) ──────
                StatefulBuilder(
                  builder: (context, setLocalState) {
                    return StoreSectionsGroup(
                      mainCategories: _platformCategories,
                      selectedIds: cubit.selectedCategoryIds.toList(),
                      onToggle: (id) {
                        cubit.toggleCategory(id);
                        setLocalState(() {});
                      },
                      onManageProducts: () =>
                          context.go(ManageProductsScreen.routePath),
                    );
                  },
                ),
                Gap(40.h),

                // ── Notifications (self-contained; persists via /users/profile) ──
                const VendorNotificationsSection(),
                Gap(40.h),

                // ── Bottom Action Bar ─────────────────────────────────
                const Divider(color: Color(0xFFE2E8F0), thickness: 1),
                Gap(20.h),
                BlocBuilder<StoreCubit, StoreState>(
                  buildWhen: (_, current) =>
                      current is StoreUpdateLoading ||
                      current is StoreUpdateSuccess ||
                      current is StoreUpdateError,
                  builder: (context, state) {
                    final isSaving = state is StoreUpdateLoading;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AppTextButton(
                          text: 'Cancel',
                          // popOrGo: this screen is reachable via context.go
                          // (store hero → Edit), which leaves nothing to pop.
                          onPressed: () =>
                              context.popOrGo(StoreProfileScreen.routePath),
                          buttonMinSize: Size(0, 0),
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.w,
                            vertical: 12.h,
                          ),
                          borderRadius: 10.r,
                          backgroundColor: Colors.transparent,
                          borderSide: const BorderSide(
                            color: AppColors.mainDarkBlueColor,
                          ),
                          textStyle: TextStyle(
                            fontFamily: FontFamilyHelper.cairo,
                            fontSize: 18.sp,
                            fontWeight: FontWeightHelper.bold,
                            color: AppColors.mainDarkBlueColor,
                          ),
                        ),
                        Gap(16.w),
                        isSaving
                            ? const CircularProgressIndicator(
                                color: AppColors.mainDarkBlueColor,
                              )
                            : AppTextButton(
                                text: 'Save All Changes',
                                onPressed: () =>
                                    context.read<StoreCubit>().updateBrand(),
                                buttonMinSize: Size(0, 0),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 24.w,
                                  vertical: 12.h,
                                ),
                                borderRadius: 10.r,
                                textStyle: TextStyle(
                                  fontFamily: FontFamilyHelper.cairo,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeightHelper.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ],
                    );
                  },
                ),
                Gap(40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
